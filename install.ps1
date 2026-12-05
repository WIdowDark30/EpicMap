[CmdletBinding()]
param([string]$LichPath, [string]$PackagePath, [switch]$NoPrompt)
$ErrorActionPreference = 'Stop'
# Resolve after parameter binding: PSScriptRoot may be empty in a parameter default on Windows PowerShell.
if (!$PackagePath) { $PackagePath = Split-Path -Parent $MyInvocation.MyCommand.Path }

function Test-LichRoot([string]$Path) {
    (Test-Path -LiteralPath (Join-Path $Path 'lich.rbw') -PathType Leaf) -or
    (Test-Path -LiteralPath (Join-Path $Path 'lich.rb') -PathType Leaf)
}

function Get-LichRoot([string]$Path) {
    $item = Get-Item -LiteralPath ([Environment]::ExpandEnvironmentVariables($Path.Trim().Trim('"'))) -ErrorAction SilentlyContinue
    if (!$item) { return }
    if (!$item.PSIsContainer) { $item = $item.Directory }
    while ($item) {
        if (Test-LichRoot $item.FullName) { return $item.FullName }
        $item = $item.Parent
    }
}

function Find-Lich([string[]]$Roots) {
    $found = @()
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($root in $Roots | Where-Object { $_ } | Select-Object -Unique) {
        if (!(Test-Path -LiteralPath $root -PathType Container)) { continue }
        $queue = @(@{ Path = (Get-Item -LiteralPath $root).FullName; Depth = 0 })
        while ($queue.Count) {
            $item = $queue[0]
            $queue = @($queue | Select-Object -Skip 1)
            if (!$seen.Add($item.Path)) { continue }
            if (Test-LichRoot $item.Path) { $found += $item.Path; continue }
            if ($item.Depth -ge 4) { continue }
            foreach ($child in Get-ChildItem -LiteralPath $item.Path -Directory -ErrorAction SilentlyContinue) {
                # OneDrive cloud folders are reparse points too. Only skip actual links/junctions.
                if (!$child.LinkType -and $child.Name -notmatch '^(epicmap-backup|node_modules|\.git)') {
                    $queue += @{ Path = $child.FullName; Depth = $item.Depth + 1 }
                }
            }
        }
    }
    @($found | Sort-Object -Unique)
}

function Get-PackageMap([string]$Root) {
    $queue = @(@{ Path = $Root; Depth = 0 })
    while ($queue.Count) {
        $item = $queue[0]; $queue = @($queue | Select-Object -Skip 1)
        $complete = $true
        foreach ($name in @('index.html','app.js','gs4map-data.js','style.css','panels.js','preference-store.js','preferences.js','readability.js','world-map.js','paid-events.js','events/inquisitor.png','events/duskruin.png','events/ebon-gate.png','events/rumor-woods.png','events/lumnis.png','events/reim.png')) {
            if (!(Test-Path -LiteralPath (Join-Path $item.Path $name) -PathType Leaf)) { $complete = $false }
        }
        if ($complete -and (Test-Path -LiteralPath (Join-Path $item.Path 'maps') -PathType Container)) {
            if (@(Get-ChildItem -LiteralPath (Join-Path $item.Path 'maps') -File).Count) { return $item.Path }
        }
        if ($item.Depth -ge 3) { continue }
        foreach ($child in Get-ChildItem -LiteralPath $item.Path -Directory -ErrorAction SilentlyContinue) {
            if ($child.Name -ieq 'EpicMap' -and !$child.LinkType) {
                $queue += @{ Path = $child.FullName; Depth = $item.Depth + 1 }
            }
        }
    }
    throw 'Incomplete package. Right-click the complete Windows ZIP, choose Extract All, then run Install-EpicMap.cmd from that extracted folder. Do not run it inside the ZIP or copy only the installer.'
}

function Invoke-EpicMapInstall([string]$Target, [string]$Package) {
    $Package = (Get-Item -LiteralPath $Package).FullName
    $map = Get-PackageMap $Package
    $launcher = Join-Path $Package 'scripts/epicmap.lic'
    if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) { throw 'Missing scripts/epicmap.lic. Extract the entire Windows package, including its scripts folder.' }
    $code = Get-Content -LiteralPath $launcher -Raw
    if ($code -notmatch 'module EpicMap' -or $code -notmatch 'EpicMap.run') { throw 'The package does not contain the EpicMap companion. Download the complete official Windows package.' }
    $root = Get-LichRoot $Target
    if (!$root) { throw "Cannot find Lich at $Target. Select the Lich folder containing lich.rbw and scripts, not the Ruby4Lich5 runtime folder. You may also select lich.rbw itself." }
    Write-Host "Installing into Lich: $root"
    $destination = Join-Path $root 'EpicMap'
    $scriptTarget = Join-Path $root 'scripts/epicmap.lic'
    $configTarget = Join-Path $root 'data/epicmap/config.json'
    $backup = Join-Path $root ('epicmap-backup-' + [DateTime]::Now.ToString('yyyyMMdd-HHmmss-ffff') + '-' + [guid]::NewGuid().ToString('N').Substring(0,6))
    # Stage all sources before touching the destination. This supports extracting into Lich itself.
    $stage = Join-Path ([IO.Path]::GetTempPath()) ('epicmap-install-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $stage | Out-Null
    $entries = @()
    foreach ($file in Get-ChildItem -LiteralPath $map -Recurse -File) {
        $relative = $file.FullName.Substring($map.Length).TrimStart('\','/')
        $entries += @{ Source = $file.FullName; Target = (Join-Path $destination $relative); Relative = ('EpicMap/' + $relative) }
    }
    $entries += @{ Source = $launcher; Target = $scriptTarget; Relative = 'scripts/epicmap.lic' }
    $config = @{}
    if (Test-Path -LiteralPath $configTarget) {
        try { $old = Get-Content -LiteralPath $configTarget -Raw | ConvertFrom-Json; foreach ($p in $old.PSObject.Properties) { $config[$p.Name] = $p.Value } } catch { }
    }
    $config.dir = $destination
    $configSource = Join-Path $stage 'config.json'
    [IO.File]::WriteAllText($configSource, ($config | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
    $entries += @{ Source = $configSource; Target = $configTarget; Relative = 'data/epicmap/config.json' }
    $changed = @()
    try {
        foreach ($entry in $entries) {
            $staged = Join-Path $stage ('payload/' + $entry.Relative)
            New-Item -ItemType Directory -Path (Split-Path $staged -Parent) -Force | Out-Null
            Copy-Item -LiteralPath $entry.Source -Destination $staged -Force
            $entry.Staged = $staged
            $entry.Existed = Test-Path -LiteralPath $entry.Target -PathType Leaf
            if ($entry.Existed) {
                $saved = Join-Path $backup $entry.Relative
                New-Item -ItemType Directory -Path (Split-Path $saved -Parent) -Force | Out-Null
                Copy-Item -LiteralPath $entry.Target -Destination $saved -Force
                $entry.Backup = $saved
            }
        }
        foreach ($entry in $entries) {
            New-Item -ItemType Directory -Path (Split-Path $entry.Target -Parent) -Force | Out-Null
            $changed += $entry
            Copy-Item -LiteralPath $entry.Staged -Destination $entry.Target -Force
            if ((Get-FileHash -LiteralPath $entry.Staged).Hash -ne (Get-FileHash -LiteralPath $entry.Target).Hash) { throw "Copy verification failed: $($entry.Target)" }
        }
        Write-Host "SUCCESS: EpicMap installed and verified in $destination" -ForegroundColor Green
        Write-Host "Companion: $scriptTarget"
        if (Test-Path -LiteralPath $backup) { Write-Host "Backup: $backup" }
        if (Test-Path -LiteralPath (Join-Path $root 'scripts/epicmap_download.lic')) {
            Write-Host 'The old epicmap_download script is still present. Use the exact command ;epicmap (not ;epicmap_download). It has not been deleted.'
        }
        Write-Host 'In game: ;kill epicmap, then ;epicmap. The printed http://localhost address opens in your browser.'
        Write-Host 'Do not open Epic Map.url in a text editor or run the downloader again. Reload the map with Ctrl+F5.'
        return $destination
    } catch {
        $problem = $_
        $restoreErrors = @()
        foreach ($entry in $changed) {
            try {
                if ($entry.Existed) { Copy-Item -LiteralPath $entry.Backup -Destination $entry.Target -Force }
                elseif (Test-Path -LiteralPath $entry.Target -PathType Leaf) { Remove-Item -LiteralPath $entry.Target -Force }
            } catch { $restoreErrors += $_.Exception.Message }
        }
        if ($restoreErrors.Count) { throw "Copy failed: $($problem.Exception.Message). Restore files from $backup. Rollback errors: $($restoreErrors -join '; ')" }
        throw "Installation failed; changed files were restored. $($problem.Exception.Message)"
    } finally {
        # This exact directory was created above; never remove a user-selected path.
        if ((Split-Path $stage -Leaf) -like 'epicmap-install-*' -and (Split-Path $stage -Parent) -eq ([IO.Path]::GetTempPath()).TrimEnd('\','/')) {
            Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# Dot-sourcing exposes functions to the integration tests without running setup.
if ($MyInvocation.InvocationName -ne '.') {
    $log = Join-Path ([IO.Path]::GetTempPath()) ('EpicMap-install-' + [DateTime]::Now.ToString('yyyyMMdd-HHmmss') + '.log')
    $transcribing = $false
    try {
        Start-Transcript -LiteralPath $log -Force | Out-Null; $transcribing = $true
        Write-Host 'EpicMap Windows Setup'
        Write-Host 'Choose the Lich folder containing lich.rbw and scripts, NOT the Ruby4Lich5 runtime folder.'
        # Validate before prompting, including when Windows is browsing inside a ZIP.
        $null = Get-PackageMap ((Get-Item -LiteralPath $PackagePath).FullName)
        if (!$LichPath) { $LichPath = Get-LichRoot $PackagePath }
        if (!$LichPath) {
            $roots = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments'), "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Lich5", 'C:\Lich5')
            foreach ($drive in @($env:OneDrive,$env:OneDriveConsumer,$env:OneDriveCommercial)) {
                if ($drive) { $roots += "$drive\Desktop"; $roots += "$drive\Documents"; $roots += "$drive\Lich5" }
            }
            $candidates = @(Find-Lich $roots)
            if ($NoPrompt) { throw 'Specify -LichPath when using -NoPrompt.' }
            for ($i=0; $i -lt $candidates.Count; $i++) { Write-Host "$($i+1). $($candidates[$i])" }
            do {
                $answer = Read-Host 'Enter the number for the Lich you use, or paste its folder path (blank cancels)'
                if (!$answer.Trim()) { throw 'Installation cancelled. No files were installed.' }
                $number = 0
                if ([int]::TryParse($answer, [ref]$number) -and $number -gt 0 -and $number -le $candidates.Count) { $LichPath = $candidates[$number-1] }
                else { $LichPath = Get-LichRoot $answer }
                if (!$LichPath) { Write-Host 'Lich not found there. You can paste the path to lich.rbw or its folder.' }
            } until ($LichPath)
        }
        $null = Invoke-EpicMapInstall $LichPath $PackagePath
        Write-Host "Setup log: $log"
    } catch {
        Write-Host "SETUP FAILED: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Setup log: $log. Copy the error above when asking for help."
        if ($transcribing) { Stop-Transcript | Out-Null }
        exit 1
    }
    if ($transcribing) { Stop-Transcript | Out-Null }
}
