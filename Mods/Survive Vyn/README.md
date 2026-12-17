# Survive Vyn

Survive Vyn is a survival overhaul for **Enderal: Forgotten Stories (Special Edition) 2.1.4.4**, made for the Tides of Vyn mod pack. It adds Stress, Sleep, Hunger, Thirst, Temperature, Oxygen, new diseases, and region-specific debuffs across Vyn. Every change is announced with a short first-person diary line in the HUD notification area, which Dear Diary restyles as paper.

> **Status: source release.** This folder has every Papyrus script, the MCM menu and a step-by-step Creation Kit guide. The plugin (`SurviveVyn.esp`) has to be built once in the Creation Kit by following [Docs/CK-Build-Guide.md](Docs/CK-Build-Guide.md). The scripts have not been compiled or tested in game yet.

## Features

### Needs

| Need | Goes up when | Goes down when | Penalty |
| --- | --- | --- | --- |
| **Stress** | You are in combat (0.4 per real second) | Out of combat over time, faster while seated, sleeping, alcohol | Drains magicka from 25. At 100 you go **insane**. |
| **Sleep** (tiredness) | Awake (1.5 per game hour) | Sleeping in beds, bedrolls and tents, or sitting or waiting in chairs | Drains magicka from 50. |
| **Hunger** | Over time (2 per game hour) | Eating food or ingredients | Drains health from 50. **Death after 7 game days without eating.** |
| **Thirst** | Over time (3 per game hour, x1.5 when hot) | Drinking water, wine, ale, mead, milk, tea, soups and potions | Drains stamina from 50 and health from 75. **Death after 3 game days without drinking.** |
| **Temperature** | Hot regions, fires, daytime heat | Cold regions, snow, rain, night, mountain water | Damages health past ±60. Long exposure past ±75 can give Frost Lung or Sun Fever. |
| **Oxygen** | Recovers on normal ground | Underwater (60 real seconds of air), above the high-altitude height, and in King's Mountain Pass | Suffocation damage. **At 0 in King's Mountain Pass you die instantly.** |

### Insanity

When Stress reaches 100 the player loses control. The player becomes AI driven, every control is disabled, and the player attacks the nearest NPC or creature until the player dies. If nothing is around to fight, health drains slowly so the episode always ends. The MCM has an emergency release in case something goes wrong.

### Water

- Drinking wine, ale, mead, rum and other bottled drinks gives you an **Empty Bottle**.
- Stand in any water and use the **Fill Bottles** lesser power to fill every empty bottle you carry.
  - Near a well or spring: **Clean Water**.
  - Rivers, lakes and ponds: **Dirty Water**, with a **50% chance of River Rot** when you drink it.
  - The sea or ocean: **Salt Water**, with an **85% chance of death** when you drink it raw. Survivors get Brine Sickness.
- Distill dirty or salt water into clean water at any cooking pot or cooking spit, including Campfire cooking pots.

### New diseases

| Disease | Caught from | Effect |
| --- | --- | --- |
| Fungal Bloom | Entering Whisperwood | -50 health, -50 stamina, -50 magicka until cured |
| River Rot | Dirty water (50%) | Weakens stamina and health regeneration |
| Brine Sickness | Surviving salt water | Lowers health |
| Frost Lung | Hours at extreme cold | Lowers stamina |
| Sun Fever | Hours at extreme heat | Lowers magicka and stamina |

All of them are normal diseases, so cure disease potions and shrines remove them.

### Regional debuffs

| Region | Debuff |
| --- | --- |
| Suncoast | Very humid and hot. Endurance (stamina) is lowered by 30 for as long as you are in the region. |
| Ark | None |
| Heartlands | Rain and thunderstorms dramatically cut visibility and wash dirt and blood off the player (Dirt and Blood). |
| Whisperwood | Fungal Bloom disease, -50 health, stamina and magicka until it is cured. |
| Dark Valley | Undead plague: **40% chance on entering** to turn into a Lost One. You lose control and attack the nearest creatures until you die. |
| Frostcliff Mountains | Dramatically colder. Snow and mountain water are lethal without fire. |
| Crystal Forest | Arcane fever rises every **30 real minutes** spent in the region. |
| Farmers Coast | None |
| Goldenforst | None |
| Thalgard | Radiation. Rads build up in the region (faster in rain) and lower your max health by 1 per 10 rads. They stay until you drink a **Rad Purge**. 1000 rads is death. |
| Powder Desert | Toxic dust. Toxin builds up outdoors and drains health. Healing potions remove it. Above 40 toxin the screen sways and blurs with nausea. |
| King's Mountain Pass | Oxygen drains outdoors. Drink an **Oxygen Tonic** or leave the pass. At 0 oxygen you die instantly. |

Every number above can be changed in the MCM.

### Diary notifications

Each stat sends a one-line diary entry when it crosses 25, 50, 75 or 100, in both directions. For example "My lips are dry." when you get thirsty and "My thirst is quenched." after drinking. Diseases, regions, radiation and toxin also have their own lines. There are two variants for each case, picked at random. The **Check Condition** lesser power and the MCM show every stat at once.

## Requirements

| Requirement | Why |
| --- | --- |
| Enderal SE 2.1.4.4 | Base game |
| SKSE64 for your Enderal SE runtime | Script extender |
| Address Library for SKSE Plugins | Needed by the SKSE plugins below |
| powerofthree's Papyrus Extender | Water, underwater and nearby actor checks |
| MCM Helper and the MCM Helper Patch for Enderal SE | Settings menu |
| Dear Diary - Paper UI Replacer (recommended) | Paper look for the notifications |
| Dirt and Blood (optional) | Heartlands rain washing |
| Campfire (optional) | Tents and camp cooking pots |

All of these except the base game are already in the Tides of Vyn mod list.

## Compatibility

- **SunHelm Survival** (and the SunHelm Enderal patch) also does hunger, thirst, sleep and cold. Running both doubles every need. Turn off SunHelm's needs in its MCM, or turn off the matching Survive Vyn modules.
- Region detection uses Locations, so mods that add new Locations inside a region need those Locations added to the region list (see the CK guide).
- Survive Vyn changes no vanilla or Enderal records. It only adds new ones.

## Installing with Vortex

1. Build `SurviveVyn.esp` and compile the scripts as described in [Docs/CK-Build-Guide.md](Docs/CK-Build-Guide.md).
2. Zip the **contents** of the `Data` folder so the archive root holds `SurviveVyn.esp`, `Scripts/`, `Source/` and `MCM/`.
3. Drag the zip into Vortex, enable it, deploy, and let LOOT sort it after the Tides of Vyn plugins.
4. Start a new game or load a save. The two lesser powers are added automatically, and the MCM appears as "Survive Vyn" after a minute.

For Nexus Mods, upload the same zip as the main file.

## Uninstalling

Open the MCM, press **Prepare to uninstall**, save, quit, and remove the mod. Removing a script mod from a running save always carries some risk, so keep a backup save.

## Files

```
Data/
  Source/Scripts/   Papyrus source (.psc)
  MCM/Config/SurviveVyn/config.json    MCM layout
  MCM/Config/SurviveVyn/settings.ini   default settings
Docs/
  CK-Build-Guide.md  every record to create in the Creation Kit
```
