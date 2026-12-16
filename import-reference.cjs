// Source: DOM-visible marker names, types and positions on SureAI's map, 2026-12-16.
// These are map metadata, not game world coordinates. Paper placement is approximate.
const fs = require('node:fs');
const path = require('node:path');
const descriptions = {
  'Shack': 'A small building or cabin marked on the world map. This marker identifies the building rather than its interior rooms.',
  'Settlement': 'A settlement or inhabited-site marker. It identifies a group of buildings or an individual named residence.',
  'Lighthouse': 'A lighthouse landmark. These coastal towers provide recognizable reference points when exploring the shoreline.',
  'Landmark': 'A named point of interest on the world map. Landmarks identify distinctive sites beyond the main towns and dungeon entrances.',
  'Pyrean Ruin': 'An ancient ruin marked on the world map. This marker identifies the site; underground chambers are not shown on this paper chart.',
  'Camp': 'An encampment marked on the world map. It represents an outdoor stopping place or camp rather than a town.',
  'Doomstone': 'A standing-stone site marked on the world map. Look for a circle or grouping of stones when exploring this location.',
  'Pass': 'A named passage through the landscape. This marker serves as a route landmark between surrounding areas.',
  'City': 'A city or city-district marker. Nearby markers may identify separate gates, quarters, or important buildings in the same urban area.',
  'Docks': 'A harbor or landing-place marker. It identifies access to the shoreline and a place associated with boats or shipping.',
  'Barracks': 'A military barracks within Ark. This marker identifies the barracks rather than the surrounding city quarter.',
  'Fort': 'A fortified site marked on the world map. Forts and castles are useful landmarks for navigating the surrounding landscape.',
  'Cave': 'An underground-area entrance marked on the world map. The marker identifies the entrance; interior passages are not represented here.',
  'Clearing': 'An outdoor site marked with a clearing symbol. This is a landscape point of interest rather than a city or fort.',
  'Farm': 'A farm or rural-property marker. It identifies a named site associated with Enderal’s countryside.',
  'Mine': 'A mine or excavation entrance marked on the world map. Underground workings are separate from the surface chart.',
  'Ruins': 'A ruined site marked on the world map. The marker locates the remains of an older structure or complex.',
  'Dragon Lair': 'A location marked with the dragon-lair symbol. This distinctive map icon separates the site from nearby caves and ruins.',
  'Tower': 'A watchtower landmark. Towers mark elevated structures that can help orient a route through the surrounding terrain.',
  'Shipwreck': 'A ship-related coastal marker. It locates a vessel site on the world map rather than an inland settlement.',
  'Stronghold': 'A defensive stronghold marker. It identifies part of a fortified position on Enderal’s world map.',
  'Town': 'A named town marked on the world map. Town markers provide useful reference points for planning journeys to nearby sites.',
  'Tavern': 'A tavern landmark on the world map. This named inn serves as a recognizable stopping point on an overland route.',
  'Grove': 'An outdoor location marked with a grove symbol. The marker distinguishes a wooded or landscape site from nearby buildings.',
  'Mill': 'A mill or related worksite marked on the world map. These rural landmarks help identify routes between settlements.',
  'Myrad Tower': 'A Myrad transport station. Myrads provide a way to travel between established tower destinations across Enderal.',
  'Altar': 'A temple or altar landmark. This marker identifies a religious site on the surface chart.',
  'Shrine': 'A shrine marked on the world map. The marker identifies a small religious landmark rather than a town.'
};
const custom = {
  'Riverville': 'A village on the Sun Coast and an early destination after arriving in Enderal. The surrounding countryside includes farms, mills, caves, and routes farther inland.',
  'Duneville': 'A settlement in the Powder Desert in southeastern Enderal. Its position makes it a useful landmark for journeys through the desert and nearby coastal sites.',
  'Sun Temple': 'The Holy Order’s seat in Ark. The temple complex is a major landmark above the city and an important destination in Enderal’s main story.',
  'Ark, Harbor': 'Ark’s waterfront district and landing area. This marker identifies the harbor below the city, separate from the Harbor Gate and the other quarters.',
  'Ark, Marketplace': 'The marketplace district of Enderal’s capital. This marker identifies the central market area rather than a particular shop or merchant.',
  'Ark, Foreign Quarter': 'One of Ark’s city quarters. Use this marker to distinguish the Foreign Quarter from the marketplace, noble district, and surrounding gates.',
  'Ark, Nobles Quarter': 'Ark’s noble district. This marker identifies a separate city quarter rather than the Sun Temple or the marketplace.',
  'Ark, South Quarter': 'The southern quarter of Ark. It is one of several distinct districts shown around the capital on the world map.',
  'Entrance to the Undercity': 'An entrance to the Undercity beneath Ark. The surface marker identifies an access point; it does not map the underground districts.',
  'Ark, Harbor Gate': 'A named gate associated with Ark’s harbor. This marker identifies the entrance separately from the waterfront district.',
  'Ark, Northern Gate': 'The northern entrance to Ark. A useful reference point when following routes between the capital and the land to its north.',
  'Ark, West Gate': 'The western entrance to Ark. This marker distinguishes the city gate from the nearby western-wall Myrad station.',
  'Fogville': 'A town in Enderal’s western Dark Valley. Its harbor, mine, and sewer exit have their own separate world-map markers.',
  'Frostcliff Tavern': 'A named roadside tavern in the Frostcliff region. The nearby Myrad Tower is a separate travel destination on this chart.',
  "Yero's House": 'Yero’s rural home on the Sun Coast. This named property is associated with the early part of the journey and is distinct from the village of Riverville.',
  'Thalgard': 'A city site in eastern Enderal. The nearby Crematory and other eastern landmarks are shown as separate locations.',
  'The Living Temple': 'A named temple site in western Enderal. This is separate from the Sun Temple in Ark and the Old Temple near Fogville.'
};
const rows = fs.readFileSync(path.join(__dirname,'reference-locations.txt'),'utf8').trim().replace(/^\uFEFF/,'').split(/\r?\n/);
const locations = rows.map(row => {
  const [name,sx,sy,category] = row.split('|');
  return {id:name.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/[^a-z0-9]+/g,'-').replace(/-$/,''),name,category,
    x:Math.round((+sx+356)/1.5),y:Math.round((+sy+570)/1.5),
    description:custom[name] || `${name}: ${descriptions[category]}`,
    descriptionKind:custom[name]?'location-overview':'map-symbol-overview',
    positionAccuracy:'approximate',source:'https://map.enderal.sureai.net/'};
});
fs.writeFileSync(path.join(__dirname,'../data/locations.json'),JSON.stringify(locations,null,2)+'\n');
require('./build-data.cjs');
