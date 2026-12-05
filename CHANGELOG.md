# Changelog

Release notes for EpicMap. The release workflow (`.github/workflows/release.yml`)
publishes the section whose version matches `package.json` as the GitHub release
body, then adds the download, installation and verification sections itself.

How to write a section:

- Heading: `## [X.Y.Z] - YYYY-MM-DD - Release title`. The title becomes the
  release name, `EpicMap vX.Y.Z - Release title`.
- Use `###` headings for the feature sections. The release body shows them as `##`.
- Images may use repository paths, such as `screenshots/example.png`. The workflow
  links them to the tagged commit.
- An optional `### Installation notes` section is added as bullets under the
  generated **Downloads and installation** section rather than shown on its own.
- Releases before 1.2.6 were assembled by hand, and their notes are reproduced
  here for reference.

## [1.2.10] - 2026-12-05 - Click to Travel

### Send go2 from the map

- Add an opt-in Click travel switch for world and original local-map room clicks, plus Go there buttons in room and hunting details.
- Route numeric go2 destinations to the selected character through the local Lich companion, including characters sharing another character’s server.
- Acknowledge actual script startup, reject duplicate pending requests and active go2 trips, and provide useful offline, old-companion and connection errors.
- Require local host and origin checks and a session token. Never accept arbitrary commands, retry automatically, or send commands when dragging or browsing.
- Preserve paid-event pictures, original map data, local follow and zoom. Verify locally before publication.

### Installation notes

- Update the Lich companion on all characters: stop epicmap, then start it again (other characters can use noopen). Reload the map with Ctrl+F5. Old companion versions cannot send travel commands.

## [1.2.9] - 2026-12-05 - Paid Events Portal Guide

### Illustrated event destinations

- Add a symbolic southeastern-water inset for The Inquisitor, Duskruin, Ebon Gate, Rumor Woods, Trials of Lumnis and Reim, with separate researched illustrations and source-linked descriptions.
- Keep a world-map and minimap marker on the appropriate event picture when the local map closes, including when standing still. Close and Escape keep the local map dismissed throughout that event until Follow is selected again.
- Retain original map geography, room data, local zoom, hunting features and mainland tracking. Do not draw fictional travel trails through the portal guide.
- Validate the new guide and all six images in the installer and release archive. Tested locally, including live in-game character tracking, before publication.

## [1.2.8] - 2026-12-05 - Event Map Following

### Follow event and pocket maps

- Follow opens the local artwork when a tracked room has local coordinates but no world-overview anchor, including Brayern Isle on the Nyessem map.
- Tracks the Beach, Jungle Path and Cliffside Watch route without resetting local zoom or allowing another character to steal Follow.
- Closing the local map is respected until Follow is explicitly re-enabled or the character changes maps. Returning to a world-mapped room resumes the world view.
- Local character markers include names. The Live panel clearly labels local maps and rooms with no map coordinates yet.
- Adds offline and real-browser regression checks for the reported route. Existing map artwork and room data remain unchanged.

## [1.2.7] - 2026-11-28 - Reliable Windows Setup

### Windows installation repairs

- Supports extracting the complete package directly into Lich instead of rejecting that layout.
- Stages sources before copying, verifies every installed file, backs up replaced files and restores changed files on a failed copy.
- Finds nested packages, accepts the Lich folder, lich.rbw or scripts path, and explains that Ruby4Lich5 is the runtime rather than the Lich installation.
- Allows selecting the intended Lich installation and follows normal OneDrive cloud folders while skipping actual links and junctions.
- Repairs stale saved map paths and explicitly verifies that scripts/epicmap.lic is installed. Explains the difference between the companion and the older epicmap_download script without deleting the downloader.
- Keeps setup errors visible and writes a help log. Adds real fresh-install, upgrade, in-place, nested-folder and failed-copy rollback tests on Windows PowerShell 5.1 and PowerShell 7.
- Stops packaging the optional .url/.webloc shortcuts, which can open as link text depending on Windows file associations. Start the map with ;epicmap.

Map features, artwork, room data and the Lich companion are unchanged from 1.2.6.

### Installation notes

- Choose the Lich folder containing lich.rbw and scripts, not Ruby4Lich5. Wait for SUCCESS and the printed companion path before running ;epicmap.

## [1.2.6] - 2026-11-26 - Easy Windows Installation

### Installation fixes

- **Guided Windows installer:** extract the complete Windows ZIP and double-click **Install-EpicMap.cmd**. It finds Lich, including OneDrive and nested folders, and asks which installation to use when there are several.
- Finds nested assets such as `Lich5/EpicMap/EpicMap/index.html`.
- Installer validates the complete package and backs up existing files before replacement.
- Custom map paths persist: `;epicmap dir="D:\My Maps\EpicMap"`. Use `;epicmap resetdir` for automatic discovery.
- Clear errors and troubleshooting in README.md.

All map features, artwork, data and credits from 1.2.5 are preserved.

## [1.2.5] - 2026-11-25 - Illustrated World and Steady Navigation

### A new illustrated world

The zoomed-out overview now features new illustrated terrain with shaded mountains, forests, rivers and coastal water. Labels are drawn separately so they remain crisp and avoid town and hunting markers. Addresses #1.

Choose **Illustrated atlas**, **Minimal vector atlas**, or **Original artwork** under **Layers > World background**. Your choice is remembered with your other preferences. The illustration is AI-assisted decorative artwork based on the credited Simutronics map, not a new official geographic survey or route source. Room coordinates, detailed map images and navigation data are unchanged.

![EpicMap 1.2.5 illustrated overview](screenshots/08_illustrated_world.png)

### Steadier navigation

- **Zoom stays put:** following between maps preserves your chosen zoom, including long transitions and rapid updates. Area-map dialogs retain zoom too. Optional zoom-to-room applies only when enabling Follow. Addresses #2.
- **Pan without losing Follow:** dragging no longer disables Follow or changes the selected character. Tracking yields during a drag or pinch, then resumes on the next character move. Click Follow or press F to pause intentionally. Addresses #3.
- Includes the wider zoom range, saved preferences and panel controls from the earlier local update.

## [1.2.4] - Wider Zoom Range

Not published as a separate release; first shipped in 1.2.5.

### Wider zoom range

Zoom out four times farther in flat and 3D tilted views. The world-view starting position and maximum zoom-in are unchanged. Saved zoom preferences still work.

## [1.2.3] - 2026-11-09 - Saved Preferences

### Saved preferences

Open **Layers > Preferences**.

- **Remember my preferences:** automatically saves hunting levels, region, strict matching, map layers, effects, tilt, zoom and map position, tracking controls, selected character, trail duration, selected tab, area night ink, and panel visibility. Enabled by default.
- **Save now:** immediately saves your current settings.
- **Reset preferences:** restores defaults.
- Turn remembering off to clear saved settings and keep changes for this visit only.

Settings are saved in the current browser for the same site address. They do not sync across computers. The map still works if browser storage is unavailable.

Includes the independent hide/show controls for the left panel and minimap from v1.2.2.

## [1.2.2] - 2026-11-09 - Full Download

### New in v1.2.2

- Hide the left map controls and minimap independently for a cleaner map view.
- Small Show controls and Show minimap buttons restore each panel.
- Press B for controls or M for the minimap when not typing.
- Panel visibility is remembered when browser storage is available. Hunting filters, in-range glow, and live tracking continue while panels are hidden.

### Included

All map images, room and creature data, hunting finder, live character tracking, fading trails, and the Lich companion script.

## [1.2.1] - 2026-11-09 - Initial Release

EpicMap brings GemStone IV's towns, connected maps, rooms, and hunting areas into one interactive world view, with optional live character tracking through Lich.

### Highlights in v1.2.1

- Cleaner default view with less clutter, location shading, and separate label controls.
- In-range hunting areas glow green by default, with a dedicated toggle independent of other visual effects.
- Hunting filters for level range, region, and whether all creatures must be in range.
- Live tracking for multiple characters, selectable character following, and fading movement trails.
- Reduced browser drawing work through rendering limits and paused rendering on hidden pages.

You can also open `EpicMap/index.html` for offline map browsing and hunting searches. Live tracking requires the Lich script.

Hunting levels use bundled creature data; your build and gear still matter.
