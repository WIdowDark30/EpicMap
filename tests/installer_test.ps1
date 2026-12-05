$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
. (Join-Path $repo 'install.ps1')
$fixture = Join-Path $repo ('dist/installer-tests-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $fixture -Force | Out-Null
function Assert([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }
function New-Lich([string]$Name) {
    $root = Join-Path $fixture $Name
    New-Item -ItemType Directory -Path (Join-Path $root 'scripts') -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $root 'lich.rbw') -Value '# test Lich marker'
    return $root
}
function New-Package([string]$Root, [switch]$Nested) {
    $map = Join-Path $Root 'EpicMap'
    if ($Nested) { $map = Join-Path $map 'EpicMap' }
    New-Item -ItemType Directory -Path (Join-Path $map 'maps') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Root 'scripts') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $map 'events') -Force | Out-Null
    foreach ($name in @('index.html','app.js','gs4map-data.js','style.css','panels.js','preference-store.js','preferences.js','readability.js','world-map.js','paid-events.js','events/inquisitor.png','events/duskruin.png','events/ebon-gate.png','events/rumor-woods.png','events/lumnis.png','events/reim.png')) { Set-Content -LiteralPath (Join-Path $map $name) -Value "new $name" }
    Set-Content -LiteralPath (Join-Path $map 'maps/test.webp') -Value 'image fixture'
    Copy-Item -LiteralPath (Join-Path $repo 'scripts/epicmap.lic') -Destination (Join-Path $Root 'scripts/epicmap.lic')
    return $Root
}
$package = New-Package (Join-Path $fixture 'Download [copy] with spaces')
$lich = New-Lich 'OneDrive - Test/Desktop/Lich5/Lich5'
$desktop = Join-Path $fixture 'OneDrive - Test/Desktop'
Assert (@(Find-Lich @($desktop,$desktop)).Count -eq 1) 'Discovery or deduplication failed'
Assert ((Get-LichRoot (Join-Path $lich 'scripts')) -eq $lich) 'Selecting scripts should resolve the Lich parent'
Assert ((Get-LichRoot (Join-Path $lich 'lich.rbw')) -eq $lich) 'Selecting lich.rbw should resolve Lich'
$other = New-Lich 'Other Lich'
Assert (@(Find-Lich @($desktop,$other)).Count -eq 2) 'Multiple-install discovery failed'
$null = Invoke-EpicMapInstall $lich $package
Assert (Test-Path -LiteralPath (Join-Path $lich 'EpicMap/index.html')) 'Fresh install missing index'
Assert ((Get-FileHash -LiteralPath (Join-Path $lich 'scripts/epicmap.lic')).Hash -eq (Get-FileHash -LiteralPath (Join-Path $repo 'scripts/epicmap.lic')).Hash) 'Companion was not installed'
Set-Content -LiteralPath (Join-Path $lich 'EpicMap/user-file.txt') -Value 'keep'
Set-Content -LiteralPath (Join-Path $lich 'scripts/epicmap_download.lic') -Value 'downloader, keep me'
Set-Content -LiteralPath (Join-Path $lich 'scripts/epicmap.lic') -Value 'old companion'
Set-Content -LiteralPath (Join-Path $lich 'data/epicmap/config.json') -Value '{"dir":"C:\\Moved Folder", "other":42}'
$null = Invoke-EpicMapInstall $lich $package
Assert ((Get-Content -LiteralPath (Join-Path $lich 'EpicMap/user-file.txt') -Raw).Trim() -eq 'keep') 'User file lost'
Assert (Test-Path -LiteralPath (Join-Path $lich 'scripts/epicmap_download.lic')) 'Downloader must not be deleted'
$config = Get-Content -LiteralPath (Join-Path $lich 'data/epicmap/config.json') -Raw | ConvertFrom-Json
Assert ($config.dir -eq (Join-Path $lich 'EpicMap') -and $config.other -eq 42) 'Stale override was not repaired or config fields lost'
$backups = @(Get-ChildItem -LiteralPath $lich -Directory -Filter 'epicmap-backup-*')
Assert (@($backups | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'scripts/epicmap.lic') }).Count -gt 0) 'Launcher backup missing'
$inPlace = New-Lich 'Extracted directly in Lich'
$null = New-Package $inPlace
$null = Invoke-EpicMapInstall $inPlace $inPlace
Assert (Test-Path -LiteralPath (Join-Path $inPlace 'EpicMap/index.html')) 'In-place setup failed'
$nestedPackage = New-Package (Join-Path $fixture 'Nested package') -Nested
$null = Invoke-EpicMapInstall $other $nestedPackage
Assert (Test-Path -LiteralPath (Join-Path $other 'EpicMap/index.html')) 'Nested package failed'
$invalid = New-Package (Join-Path $fixture 'Incomplete package')
Remove-Item -LiteralPath (Join-Path $invalid 'EpicMap/app.js')
$thrown = $false
try { $null = Invoke-EpicMapInstall $other $invalid } catch { $thrown = $true }
Assert $thrown 'Incomplete package must fail'
$runtime = Join-Path $fixture 'Ruby4Lich5'
New-Item -ItemType Directory -Path $runtime | Out-Null
$thrown = $false
try { $null = Invoke-EpicMapInstall $runtime $package } catch { $thrown = $_.Exception.Message -match 'Ruby4Lich5' }
Assert $thrown 'Wrong Ruby runtime folder must have a useful error'
# Force a mid-copy failure. Verify existing files restore and newly installed files disappear.
$rollbackRoot = New-Lich 'Rollback target'
New-Item -ItemType Directory -Path (Join-Path $rollbackRoot 'EpicMap') | Out-Null
Set-Content -LiteralPath (Join-Path $rollbackRoot 'EpicMap/app.js') -Value 'old app'
$script:FailCopyTarget = Join-Path $rollbackRoot 'scripts/epicmap.lic'
function Copy-Item {
    [CmdletBinding()] param([string]$LiteralPath,[string]$Destination,[switch]$Force)
    if ($Destination -eq $script:FailCopyTarget) { $script:FailCopyTarget = ''; throw 'Simulated locked destination' }
    Microsoft.PowerShell.Management\Copy-Item @PSBoundParameters
}
$thrown = $false
try { $null = Invoke-EpicMapInstall $rollbackRoot $package } catch { $thrown = $_.Exception.Message -match 'restored' }
Remove-Item Function:\Copy-Item
Assert $thrown 'Mid-copy failure was not handled'
Assert ((Get-Content -LiteralPath (Join-Path $rollbackRoot 'EpicMap/app.js') -Raw).Trim() -eq 'old app') 'Rollback failed to restore app'
Assert (!(Test-Path -LiteralPath (Join-Path $rollbackRoot 'EpicMap/index.html'))) 'Rollback left newly installed files'
Write-Host 'Installer integration checks passed: discovery, fresh install, upgrade, in-place extraction, nested package, stale override, downloader preservation, incomplete package, wrong runtime and rollback.'

# Exercise the script entry point, transcript, exit status and literal bracket paths.
$cliRoot = New-Lich 'CLI [Lich] target'
$shell = (Get-Process -Id $PID).Path
& $shell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'install.ps1') -LichPath $cliRoot -PackagePath $package -NoPrompt
Assert ($LASTEXITCODE -eq 0) 'CLI installer returned failure'
Assert (Test-Path -LiteralPath (Join-Path $cliRoot 'scripts/epicmap.lic')) 'CLI companion missing'
& $shell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'install.ps1') -LichPath $runtime -PackagePath $package -NoPrompt
Assert ($LASTEXITCODE -eq 1) 'Wrong Lich folder should return a failure exit status'
Write-Host 'CLI success and failure exit checks passed.'

Copy-Item -LiteralPath (Join-Path $repo 'install.ps1') -Destination (Join-Path $package 'install.ps1')
& $shell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $package 'install.ps1') -LichPath $cliRoot -NoPrompt
Assert ($LASTEXITCODE -eq 0) 'Default package path failed (double-click installer entry point)'
Write-Host 'Default package location check passed.'
