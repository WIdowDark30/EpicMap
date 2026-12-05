# EpicMap

Interactive GemStone IV world map with connected areas, hunting level filters, live character tracking, fading movement trails, and customizable map layers. Works with Lich.

[Download the latest release](https://github.com/WIdowDark30/EpicMap/releases/latest)

![EpicMap v1.2.9 Paid Events guide showing six illustrated destinations and a character marker on The Inquisitor](screenshots/11_paid_events_guide.png)

**Six event destinations, one world map.** The Inquisitor, Duskruin, Ebon Gate, Rumor Woods, Trials of Lumnis and Reim each have their own artwork, event details and original local maps.

## Event maps and live tracking

**New in 1.2.9: Paid Events portal guide.** Click **Events** to visit the illustrated inset over the southeastern water. It includes The Inquisitor (Brayern Isle / Nyessem), Duskruin, Ebon Gate, Rumor Woods / Summit Academy, Trials of Lumnis, and Reim. Click a picture for researched event details, source links and original local maps. These are symbolic display locations, not new travel routes or claims about Elanthia’s geography. Existing mainland maps remain intact.

Enable **Follow** and select your character to follow their exact room on event artwork. Closing with **Close ×** or **Escape** reveals your dot on the event picture immediately, even if you stand still. It stays on the world map as you move through that event; click Follow again to reopen the local map. Brayern Isle is included on **Nyessem**, including Beach, Jungle Path and Cliffside Watch (#36652). Local zoom is preserved. Returning to a mainland room resumes world following.

Tested locally in a real browser, through a complete ZIP installation, and with live character tracking before publication.

The Live panel labels local maps and explicitly reports rooms with no map coordinates yet. Those rooms remain visible in the character list, but cannot be drawn accurately without map data. To browse a known room without live tracking, search its room number and open its area map.

## Click-to-travel (new in 1.2.10)

Select the character you want to move in the top bar, then turn on **Click travel**. Click an exact room on the world map or an original local map to start `;go2 ROOM_ID` on that character. Hunting markers use their recorded go2 destination. Event illustrations and general map pictures open details; choose a room on their local map to travel. **Go there** in room or hunting details also sends the command without enabling click mode. **Copy** still copies it for manual use.

Click travel starts **off** on every reload. Dragging, pinching, cancelled gestures and ordinary browsing do not send commands. An active go2 trip is left running; new requests report that it is busy. The browser reports whether Lich started go2, not whether the destination is reachable or the trip has finished.

**The Lich companion must be updated on every character you want to move.** After updating, run `;kill epicmap` followed by `;epicmap` on the character hosting the map; other characters use `;epicmap noopen` after stopping their old copy. Reload the map with **Ctrl+F5**. Tested locally with browser clicks, the local Ruby bridge and a complete ZIP installation before publication.

Travel requests are restricted to the local map server, authenticated per server session, and limited to mapped numeric room IDs. They cannot send arbitrary game commands. No travel requests are automatically retried.

## Windows quick start (1.2.10)

**v1.2.10 adds click-to-travel for the selected character.** Includes the illustrated Paid Events guide, local event following and the repaired Windows installer. Update both the web map and `scripts/epicmap.lic`.

1. [**Download EpicMap v1.2.10 — complete Windows ZIP**](https://github.com/WIdowDark30/EpicMap/releases/download/v1.2.10/epicmap-v1.2.10-windows.zip).
2. Right-click the ZIP and choose **Extract All**. Open the extracted folder and double-click **Install-EpicMap.cmd**. Keep the whole extracted package together.
3. Choose the Lich installation you actually use: the folder containing **lich.rbw** and **scripts**. **Ruby4Lich5 is the Ruby runtime folder, not the Lich installation.** You can enter a listed number or paste a folder path, a path to lich.rbw, or its scripts folder. If you extracted directly into Lich, setup recognizes that installation.
4. Wait for **SUCCESS: EpicMap installed and verified**. Setup prints the exact **scripts/epicmap.lic** path. Then in game run `;kill epicmap`, followed by `;epicmap`. Other characters use `;epicmap noopen`. Reload an open map tab with **Ctrl+F5**.

Setup supports nested EpicMap folders, spaces in paths and OneDrive folders. It verifies every copied file, backs up replaced files in **epicmap-backup-*** inside Lich, preserves unrelated files, and restores changed files if copying fails. It also updates the saved map path to the installed map folder.

### If the downloader or a file containing a link keeps opening

`;epicmap_download` is the old downloader, not the map companion. If `;epicmap.lic` says it does not exist, the companion has not been installed in the Lich installation you are running. Run the new installer and check the printed companion path. You do not need to delete the downloader: setup leaves it alone and installs **epicmap.lic** beside it. Use `;epicmap` after setup succeeds. Do not open **Epic Map.url** in a text editor; use the map address printed in game in your browser.

### Custom folders and manual installation

From PowerShell in the extracted folder:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -LichPath "D:\Games\Lich5"
```

For manual setup, copy the complete **EpicMap** folder into your Lich folder and **scripts/epicmap.lic** into that Lich installation's **scripts** folder. Check **Lich5/EpicMap/index.html** and **Lich5/scripts/epicmap.lic**. Keep all map images, data and credits. Run `;kill epicmap`, then `;epicmap`.

To keep maps elsewhere, run `;epicmap dir="D:\My Maps\EpicMap"`. A valid override is saved to **Lich5/data/epicmap/config.json**. Use `;epicmap resetdir` for automatic discovery. The installer resets the saved path to the folder it installs.

### Troubleshooting

- **Setup failed:** the window stays open and prints a useful error plus a **Setup log** path in your Windows temporary folder. Copy those when asking for help. Do not assume a failed setup installed the companion.
- **Incomplete package:** extract the entire complete Windows ZIP first. Running inside the ZIP, copying only the installer, or using an older update ZIP will fail.
- **Wrong folder:** choose the Lich folder containing **lich.rbw**, not **Ruby4Lich5**. When several copies exist, choose the one used to log in.
- **Access denied or locked file:** close programs locking the target files and retry in a writable Lich folder. If rollback reports an error, setup gives the backup path to restore.
- **OneDrive:** let the package finish downloading locally before setup; select **Always keep on this device** if Windows reports unavailable files.
- **No live tracking:** restart the companion on each character. The first hosts the local map; others use `;epicmap noopen`.
- **Port conflict:** use `;epicmap port=7444` on all characters and open the address printed by the launcher.

Only run the installer downloaded from this repository. Windows may show a warning for unsigned downloaded scripts; review the files before choosing to run them. The command wrapper permits the local PowerShell script for that process only; administrator access is normally unnecessary.

### Build and verification

This repository holds the complete package: the map application in **EpicMap**, the Lich launcher in **scripts**, the Windows installer and the regression tests. Run the checks with Node 20 or later and Ruby:

```bash
npm ci
npx playwright install chromium
npm run check && npm test && npm run test:browser
ruby tests/launcher_test.rb
ruby tests/travel_test.rb
pwsh -File tests/installer_test.ps1
```

Releases are built by GitHub Actions from the repository. To publish one, bump `version` in **package.json**, add its section to **CHANGELOG.md** and update this README and **UPDATE.txt**. After merging to `main`, push a `vX.Y.Z` tag or run the **Release** workflow from the Actions tab. The workflow runs every test, including the installer checks on Windows. It then builds **epicmap-vX.Y.Z-windows.zip** and **SHA256SUMS.txt** and publishes the release with notes generated from the changelog. Every pull request builds the same package as a dry run. Files marked `export-ignore` in **.gitattributes** stay out of the ZIP.

## New in 1.2.5

- **Illustrated world overview:** new shaded terrain, forests, rivers and coastlines, with crisp labels drawn separately. Choose Illustrated atlas, Minimal vector atlas, or Original artwork under **Layers > World background**. The choice is saved with your preferences. Addresses [#1](https://github.com/WIdowDark30/EpicMap/issues/1).
- **Zoom stays put:** following between maps and opening another local area map retain your chosen zoom. Optional zoom-to-room applies only when enabling Follow. Addresses [#2](https://github.com/WIdowDark30/EpicMap/issues/2).
- **Drag without losing Follow:** panning no longer disables Follow or changes the selected character. Tracking yields while you drag or pinch, then resumes on the next character move. Press **F** or click Follow to pause intentionally. Addresses [#3](https://github.com/WIdowDark30/EpicMap/issues/3).
- Includes the wider zoom range, saved preferences and independent panel controls. The Lich companion, detailed maps and room coordinates are unchanged.

The new illustration is AI-assisted decorative artwork based on the credited Simutronics map, not new official geography or route data. Original artwork remains available. All 13 offline regression tests and six headless-browser check groups passed.

### Saved preferences

Open **Layers → Preferences** to enable or disable automatic saving, **Save now**, or **Reset preferences**. Remembering is enabled by default and saves hunting filters, map layers, view and tilt, tracking controls, selected character, trail duration, selected tab, and panel visibility. Turning it off clears saved settings. Preferences stay in the same browser and site address; they do not sync between computers.

### Panel controls

- Hide the left controls and minimap independently; small Show buttons restore them.
- Press **B** for controls or **M** for the minimap when not typing.
- Visibility is remembered when browser storage is available. Hunting filters, glow, and live tracking continue while panels are hidden.

## Screenshots

### World map
Explore Elanthia and see hunting areas highlighted for your selected level range.

![EpicMap v1.2.9 world map with hunting highlights and the Paid Events area over the southeastern water](screenshots/10_world_paid_events.png)

### Event maps and your character marker
Follow your exact room on the original Nyessem map, including Brayern Isle. Close the local map to see your character on The Inquisitor picture in the Paid Events area, even while standing still. Click **Events** to zoom into the illustrated guide shown at the top of this page.

![EpicMap v1.2.9 Nyessem local map with a live character marker on Brayern Isle](screenshots/12_nyessem_live_marker.png)

### Hunting finder
Filter hunting areas by level and region, inspect creatures, and copy a `;go2` command.

![EpicMap hunting finder with creature levels and area details](screenshots/06_hunting_finder.jpg)

### Live character tracking
Follow multiple characters and see their recent movement trails through the Lich companion script.

![EpicMap live tracking with two connected characters and a movement trail](screenshots/05_live_follow.jpg)

### Tilted view
Switch to a tilted perspective to explore how towns and area maps connect.

![EpicMap tilted view showing connected area maps](screenshots/07_tilt_3d.jpg)

The event guide, world overview and Nyessem screenshots show v1.2.9 with an example character. The hunting finder, multiple-character tracking and tilted-view examples are from v1.2.1. Visible layers and settings can differ from the default view. Map artwork and data credits are included in the release README.
