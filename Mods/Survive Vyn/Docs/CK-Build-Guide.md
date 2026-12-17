# Survive Vyn: Creation Kit build guide

This guide creates `SurviveVyn.esp` and compiles the scripts. Use the Creation Kit for Skyrim Special Edition with Enderal SE loaded. Every record uses the `SV_` prefix so the script properties can be filled with **Auto-Fill All**.

## 0. Before you start

1. Install the requirements from the README into the game's `Data` folder (Vortex deploy is fine).
2. Make sure the Papyrus sources for these are in `Data/Source/Scripts`, because the compiler needs them:
   - Skyrim base scripts (`Scripts.zip` from the Creation Kit)
   - SKSE64 sources (from the SKSE archive)
   - powerofthree's Papyrus Extender sources (`PO3_SKSEFunctions.psc`, from the mod's optional source file)
   - MCM Helper sources (`MCM.psc`, `MCM_ConfigBase.psc`) and SkyUI SDK sources (`SKI_ConfigBase.psc`, `SKI_PlayerLoadGameAlias.psc`)
3. Copy `Data/Source/Scripts/SV_*.psc` from this folder into the game's `Data/Source/Scripts`.
4. Compile in this order (Gameplay > Papyrus Script Manager, or the command-line compiler): `SV_Notify`, `SV_Core`, `SV_Regions`, `SV_Berserk`, `SV_PlayerAlias`, `SV_FillWaterEffect`, `SV_ConditionEffect`, `SV_MCM`. The scripts reference each other, so compile errors about a missing `SV_` type usually just mean one is not compiled yet.
5. Load `Skyrim.esm`, `Update.esm` and `Enderal - Forgotten Stories.esm` as masters and set no active file yet. Save as `SurviveVyn.esp` when you first save.

## 1. Items

### Misc Item
| Editor ID | Name | Notes |
| --- | --- | --- |
| `SV_EmptyBottle` | Empty Bottle | Weight 0.5, value 1. Use a wine bottle model (for example `Clutter\Wine\WineBottle01A.nif`). |

### Potions (Alchemy)
Each potion needs one effect. Use `SV_WaterEffect` (below) at magnitude 5, duration 0 for the waters. Do **not** tick "Food Item" on the waters.

| Editor ID | Name | Effect | Value |
| --- | --- | --- | --- |
| `SV_WaterClean` | Clean Water | `SV_WaterEffect` | 5 |
| `SV_WaterDirty` | Dirty Water | `SV_WaterEffect` | 1 |
| `SV_WaterSalt` | Salt Water | `SV_WaterEffect` | 1 |
| `SV_RadPurge` | Rad Purge | Vanilla Restore Health 10 | 60 |
| `SV_OxygenTonic` | Oxygen Tonic | Vanilla Restore Stamina 25 | 40 |

Use a bottle model and the drinking sound `ITMPotionUse` for all of them.

### Magic Effect `SV_WaterEffect`
Archetype Value Modifier, Actor Value Stamina, Casting Fire and Forget, Delivery Self, flags Recover off, "Hide in UI" on. It restores a few stamina points so the potions have a real effect.

## 2. Diseases

Create one Magic Effect per row (Archetype **Peak Value Modifier**, Casting **Constant Effect**, Delivery **Self**, flags **Detrimental**, **Recover**). Then create one Spell per disease, Type **Disease**, Casting Constant Effect, Delivery Self, with the listed effects and magnitudes. The spell's full name is what the diary notification shows.

| Spell (Disease) | Name | Magic effects and magnitudes |
| --- | --- | --- |
| `SV_DiseaseFungalBloom` | Fungal Bloom | `SV_DisHealth` 50, `SV_DisStamina` 50, `SV_DisMagicka` 50 |
| `SV_DiseaseRiverRot` | River Rot | `SV_DisStaminaRate` 50, `SV_DisHealthRate` 50 |
| `SV_DiseaseBrineSickness` | Brine Sickness | `SV_DisHealth` 25 |
| `SV_DiseaseFrostLung` | Frost Lung | `SV_DisStamina` 30 |
| `SV_DiseaseSunFever` | Sun Fever | `SV_DisMagicka` 25, `SV_DisStamina` 15 |

| Magic Effect | Actor Value |
| --- | --- |
| `SV_DisHealth` | Health |
| `SV_DisStamina` | Stamina |
| `SV_DisMagicka` | Magicka |
| `SV_DisHealthRate` | HealRate (Archetype Value Modifier) |
| `SV_DisStaminaRate` | StaminaRate (Archetype Value Modifier) |

Give each effect the keyword `MagicDiseaseEffect` if it exists in your masters, and a short description, so it reads well in Active Effects.

## 3. Lesser powers

| Magic Effect | Archetype | Script |
| --- | --- | --- |
| `SV_FillBottlesEffect` | Script, Fire and Forget, Self, "No Duration" | `SV_FillWaterEffect` |
| `SV_ConditionEffect` | Script, Fire and Forget, Self, "No Duration" | `SV_ConditionEffect` |

| Spell | Name | Type | Effect |
| --- | --- | --- | --- |
| `SV_FillBottlesPower` | Fill Bottles | Lesser Power | `SV_FillBottlesEffect` |
| `SV_ConditionPower` | Check Condition | Lesser Power | `SV_ConditionEffect` |

Fill the script property `Core` on both magic effects with `SV_MainQuest` (do this after step 6).

## 4. Distilling recipes (Constructible Object)

Workbench keyword **CraftingCookpot** (used by cooking pots, cooking spits and Campfire pots).

| Editor ID | Creates | Needs |
| --- | --- | --- |
| `SV_RecipeDistillDirty` | 1 `SV_WaterClean` | 1 `SV_WaterDirty` |
| `SV_RecipeDistillSalt` | 1 `SV_WaterClean` | 1 `SV_WaterSalt` |
| `SV_RecipeRadPurge` | 1 `SV_RadPurge` | 1 `SV_WaterClean` and two ingredients of your choice (for example a healing herb and a mushroom from Enderal) |
| `SV_RecipeOxygenTonic` | 1 `SV_OxygenTonic` | 1 `SV_WaterClean` and an ingredient of your choice |

## 5. Form lists

| Form List | Contents |
| --- | --- |
| `SV_EmptyBottles` | `SV_EmptyBottle`, plus any empty bottle misc items from other mods |
| `SV_Drinks` | Food items that should count as drinks but whose names do not contain Water, Wine, Ale, Mead, Milk, Tea, Coffee, Juice, Rum, Beer, Brandy, Grog, Cider, Whisk or Spirit. Add TOV Pirate Drinks here if needed. |
| `SV_BottledDrinks` | Non-alcoholic drinks that should give back an empty bottle |
| `SV_CleanWaterSources` | Base objects that mark clean water: wells, springs, pumps, fountains |
| `SV_HeatSources` | Base objects that warm you: campfires, cooking spits, forges, braziers, hearth fires, Campfire mod fires |
| `SV_SaltWaterLocations` | Locations whose water is the sea (coastal Locations in Suncoast, Farmers Coast, Ark harbour) |
| `SV_DirtAndBloodSpells` | The Dirt and Blood dirt and blood spells (open Dirt and Blood in xEdit and add every "dirty" and "bloody" stage spell). Leave empty if you do not use Dirt and Blood. |

### Regions
Create 12 form lists, one per region, and fill each one with that region's Location records from `Enderal - Forgotten Stories.esm` (the parent region Location is enough when the towns and dungeons are its children; otherwise add each Location). In the Creation Kit, the Location records are under WorldData > Location.

| Order | Form List | Region |
| --- | --- | --- |
| 1 | `SV_Region01_Suncoast` | Suncoast |
| 2 | `SV_Region02_Ark` | Ark |
| 3 | `SV_Region03_Heartlands` | Heartlands |
| 4 | `SV_Region04_Whisperwood` | Whisperwood |
| 5 | `SV_Region05_DarkValley` | Dark Valley |
| 6 | `SV_Region06_Frostcliff` | Frostcliff Mountains |
| 7 | `SV_Region07_CrystalForest` | Crystal Forest |
| 8 | `SV_Region08_FarmersCoast` | Farmers Coast |
| 9 | `SV_Region09_Goldenforst` | Goldenforst |
| 10 | `SV_Region10_Thalgard` | Thalgard |
| 11 | `SV_Region11_PowderDesert` | Powder Desert |
| 12 | `SV_Region12_KingsMountainPass` | King's Mountain Pass |

Then create `SV_RegionLists` and add the 12 lists **in this order**. The order is the region id the scripts use, so it matters. Form lists keep the order you add items in; check it in xEdit if unsure.

## 6. Image space modifiers

| IMOD | Use | Suggested settings |
| --- | --- | --- |
| `SV_FogIMOD` | Heartlands storms | Duration 0 (holds until removed). Blur radius 3, brightness 0.7, saturation 0.6, tint grey-blue at 40%. Raise the blur to cut visibility more. |
| `SV_NauseaIMOD` | Powder Desert toxin | Duration 0. Double vision strength 4, blur radius 2, radial blur strength 0.3 animated with a 2-second sine curve, tint yellow-green at 20%. |
| `SV_InsanityIMOD` | Insanity | Duration 0. Tint red at 35%, contrast 1.3, radial blur 0.2. |
| `SV_LostOneIMOD` | Lost One | Duration 0. Saturation 0.1, tint sickly green at 30%, brightness 0.8. |

`SV_LostOneShader` (Effect Shader) is optional. Any pale or ghostly membrane shader works.

## 7. Quests

### `SV_MainQuest`
- Start Game Enabled, Run Once, Priority 50.
- Quest Aliases: add a Reference Alias named **Player**, Fill Type **Specific Reference**, Cell any, Ref `PlayerRef`. Attach `SV_PlayerAlias` and fill `Core` with `SV_MainQuest`.
- Scripts tab: attach `SV_Core` **and** `SV_Regions`.
  - `SV_Core`: Auto-Fill All, then set `Regions` to `SV_MainQuest` and `Berserk` to `SV_BerserkQuest`.
  - `SV_Regions`: Auto-Fill All, then set `Core` to `SV_MainQuest` and `Berserk` to `SV_BerserkQuest`.

### `SV_BerserkQuest`
- Start Game Enabled, Run Once.
- Attach `SV_Berserk`. Auto-Fill All, set `Core` to `SV_MainQuest`.

### `SV_MCMQuest`
- Start Game Enabled, Run Once.
- Add a Reference Alias **PlayerAlias** (Specific Reference `PlayerRef`) and attach `SKI_PlayerLoadGameAlias`.
- Attach `SV_MCM`. Set `Core` to `SV_MainQuest` and `Berserk` to `SV_BerserkQuest`. Type `SurviveVyn` into the `ModName` property.

## 8. Finish

1. Save the plugin.
2. Copy the compiled `SV_*.pex` files from `Data/Scripts` and `SurviveVyn.esp` into this folder's `Data`, next to `MCM/`.
3. In xEdit, run "Check for Errors" and "Clean Masters".
4. Optional: flag the plugin as ESL (it has well under 2048 records) after compacting FormIDs.

## In-game test route

1. `coc` to a Suncoast cell: the region diary line shows, stamina drops by 30, temperature rises.
2. `player.additem` a few wine bottles, drink one, check for an Empty Bottle.
3. Walk into a river, cast Fill Bottles, drink Dirty Water a few times to see River Rot.
4. Fight a few enemies and watch Stress rise in Check Condition. Set Stress to 100 with `set` on the quest or keep fighting to test insanity, then use the MCM emergency release.
5. Visit Whisperwood, Thalgard, the Powder Desert and King's Mountain Pass and check each debuff.
6. Wait 24 hours several times without eating or drinking to confirm the 3-day and 7-day death timers.
