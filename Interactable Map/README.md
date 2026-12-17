# Tides of Vyn — Enderal Interactive Atlas

A responsive, offline-capable map built from the supplied Enderal paper map. Hover or focus a colored marker for its name and description. Click a marker or a search result to keep its details open. On touchscreens, tap a marker.

## Open the map

**Online:** https://seagomatthew12-gameplayprogrammer.github.io/Enderal-Tides-of-Vyn/Interactable%20Map/

**Offline:** Double-click **index.html**. No installation, API key, subscription, or internet connection is needed for the map. External reference and wiki links require internet.

For a local web preview with Node.js installed:

```powershell
node tools/serve.cjs
```

Open http://127.0.0.1:4173. Stop the preview with Ctrl+C.

## Features

- 231 named locations (220 from the SureAI reference map and 11 added by mods in the Tides of Vyn collection), with keyboard-accessible hover cards and persistent click details.
- Search by location name or type; filter by category or visited status.
- Drag to pan, scroll to zoom, or use the +, −, and home controls.
- Use the location list to center the map on a place. Zoom in to separate crowded markers around Ark.
- Mark places visited; progress is stored in this browser when local storage is available.
- Color groups and an expandable marker legend distinguish settlements, caves, ruins, travel sites, and wilderness. Visited markers appear green.
- Uncheck **Show markers** to see the original paper map without the interactive overlay. Search and location details still work.
- Responsive layout, collapsible mobile sidebar, and tap-to-open location details.
- Keyboard: `/` focuses search; Escape closes details; when the map itself is focused, arrow keys pan, +/− zoom, and Home fits the map.

## Data accuracy and coverage

Names, map-symbol categories, and reference positions were read from the publicly rendered [SureAI interactive map](https://map.enderal.sureai.net/) on December 16, 2026. Names retain the source's spelling, including its older translations and typos. Eleven further entries cover locations added by mods in the Tides of Vyn collection, such as Forgotten Dungeons sites and player homes; their `source` field links the Nexus Mods page they came from. The catalog is not an extraction from the installed game or plugins, and it does not claim to include every Forgotten Stories or mod-added location.

**Placement is approximate.** The supplied 1331 × 1080 JPG is a different illustrated chart from the interactive reference. Coordinates were transformed to the supplied image, without a complete manual survey. Colored markers are the interactive layer; the white symbols already printed into the JPG are part of the image and are not individually interactive. Some colored markers will not line up with those printed symbols. Check positions against the game before treating this as a navigation-accurate or fully explored release.

Descriptions are newly written short overviews. Major locations have individual summaries; other entries explain the location's map-symbol type. They are not verified room-by-room guides, loot tables, enemy lists, or quest walkthroughs. `descriptionKind` distinguishes these entries in the data. Beyond the eleven mod-added entries, no Tides of Vyn changes are assumed.

## Edit locations

Edit **data/locations.json**. Each record has `id`, `name`, `category`, `x`, `y`, `description`, `descriptionKind`, `positionAccuracy`, and `source`. Coordinates are image pixels from the **top-left**: x grows right, y grows down. Keep IDs unique and stable because they identify visited records. Correct x/y against the supplied image to improve individual positions.

After edits, regenerate the browser bundle:

```powershell
node tools/build-data.cjs
```

The generated **data/locations.js** allows direct opening through `file://` without fetch restrictions. Commit both data files when publishing. The app uses text nodes for names and descriptions rather than interpreting them as HTML.

**tools/reference-locations.txt** preserves the original observed reference coordinates. **tools/import-reference.cjs** is the initial import tool: rerunning it replaces manual edits to locations.json, so use build-data.cjs for normal updates.

## Project structure

| File | Purpose |
| --- | --- |
| index.html | Accessible page and controls |
| css/style.css | Layout, map markers, hover cards, responsive styling |
| js/map.js | Pan, zoom, tooltips, search, filters, and visited state |
| data/locations.json | Editable location catalog |
| data/locations.js | Generated offline browser data |
| assets/maps/enderal-map.jpg | Original supplied map image, unchanged |
| tools/build-data.cjs | Validate data and regenerate the browser bundle |
| tools/serve.cjs | Optional localhost preview server |

## Publishing and credits

Run `node tools/build-data.cjs`, `node --check js/map.js`, and `node tools/check.cjs` to validate the catalog, syntax, and dependency-free interaction smoke checks. The interaction checks use a small DOM stand-in; verify appearance, touch input, and responsive layout in a real browser before release.

This is a static website with no build step on the server, so GitHub Pages can serve it straight from the repository:

1. In the repository on GitHub, open **Settings → Pages**.
2. Under **Build and deployment**, set **Source** to **Deploy from a branch**, then choose **main** and **/ (root)**, and save.
3. After the first deployment finishes (a minute or two, shown under the **Actions** tab), the map is live at https://seagomatthew12-gameplayprogrammer.github.io/Enderal-Tides-of-Vyn/Interactable%20Map/ . The space in the folder name appears as `%20` in the address.

Every push to main republishes the map. When locations.json changes, run `node tools/build-data.cjs` and commit both data files, since the site serves data/locations.js as committed; `node tools/check.cjs` fails if the two have drifted apart.

Enderal, its world, location names, and source cartography belong to their respective creators, including SureAI. The supplied map image has been retained unchanged; its redistribution license has not been established. Check its original permission terms before publishing it. This is an unofficial fan project and is not endorsed by SureAI. Location reference: https://map.enderal.sureai.net/ . Wiki: https://wiki.en.sureai.net/ .
