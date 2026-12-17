# Tides of Vyn mod sources

This folder holds the source files for the eight mods made for Tides of Vyn and published on Nexus by MSTheTrueNord. The list matches the [Project mods](../Documentation/modlist.md#project-mods) table.

| Mod | Nexus | Status |
| --- | --- | --- |
| [Enderal Suncoast Tropical Tree Replacer](suncoast-tropical-tree-replacer/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1211) | Waiting for files |
| [Enderal Tropical Creatures Part 1](tropical-creatures-part-1/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1215) | Waiting for files |
| [Coastal Notice Boards](coastal-notice-boards/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1220) | Waiting for files |
| [Pirate Pocket Loot](pirate-pocket-loot/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1217) | Waiting for files |
| [Casual Pirate Outfits for Enderal SE SPID](casual-pirate-outfits-spid/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1208) | Waiting for files |
| [Enderal Blood Horker Pirates SPID](blood-horker-pirates-spid/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1207) | Waiting for files |
| [Cutlasses for Enderal NPCs (SPID)](cutlasses-for-npcs-spid/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1210) | Waiting for files |
| [Seafarer Loading Screens](seafarer-loading-screens/) | [Nexus page](https://www.nexusmods.com/enderalspecialedition/mods/1218) | Waiting for files |

## Folder layout

Each mod folder mirrors the inside of its Nexus archive, relative to the game's `Data` folder, so the folder can be zipped and installed with Vortex as is.

```
<mod>/
├── README.md                    Notes, versions and changelog
├── <Plugin>.esp                 Plugin (.esp, .esm or .esl)
├── <Name>_DISTR.ini             Spell Perk Item Distributor rules
├── <Name>_SWAP.ini              Base Object Swapper rules
├── Scripts/                     Compiled Papyrus (.pex)
├── Scripts/Source/              Papyrus sources (.psc)
└── fomod/
    ├── info.xml
    └── ModuleConfig.xml         FOMOD installer
```

For a mod with more than one Nexus file (such as an add-on or a FOMOD of options), put each extra file in its own subfolder, named in the mod's README.

## What is kept in git

Kept: plugins, `.ini` configuration, Papyrus sources and compiled scripts, FOMOD XML and small FOMOD preview images.

Not kept: meshes, textures, sounds and `.bsa` archives. They are large binary assets (the tree replacer and creature core are about 100 MB and 250 MB) and they are already distributed on Nexus. The [.gitignore](.gitignore) in this folder leaves them out.
