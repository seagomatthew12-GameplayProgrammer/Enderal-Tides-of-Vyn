# Tides of Vyn Load Order

This page gives a recommended **mod installation order** for the Tides of Vyn collection. It groups the project’s tropical, creature, pirate, and quest additions so the setup is easier to review and troubleshoot.

> **Important:** This is a project-level guide based on the Tides of Vyn components documented so far. It is not a verified, complete Vortex deployment or a definitive plugin load order. Keep each mod’s required masters and patches in the order specified by its author, and use LOOT or the mod author’s instructions for plugin sorting. Do not activate a patch unless its required mods are installed.

## Recommended installation order

Install and enable the groups in order. Within a group, install the original requirement before its Tides of Vyn add-on or patch.

| Order | Group | Mods or components | Notes |
| --- | --- | --- | --- |
| 1 | Enderal SE foundation | Enderal Special Edition and its official updates | Start with a clean, working game installation. |
| 2 | Core utilities and requirements | SKSE and any required libraries or frameworks used by your selected mods, including SPID where needed | Install only the versions required by the mod pages and your game runtime. |
| 3 | World and environment foundations | Enderal-compatible landscape, tree, and environment requirements | Confirm each mod supports Enderal SE before installing. |
| 4 | Tropical tree replacer | Suncoast Tropical Tree Replacer / Enderal Suncoast Trees | Use the latest intended Trees-Only release. Check for the entrance fix or its replacement if that fix is included as a separate file. Avoid enabling two overlapping versions of the same replacer. |
| 5 | Creature frameworks and original creature mods | The original creature mods required by Tropical Creatures Part 1 | Install the source mods before the Tides of Vyn distribution and habitat files. |
| 6 | Tropical Creatures core | Tropical Creatures Part 1 — core files | This is the shared foundation for its creature additions. |
| 7 | Tropical Creatures habitats | Tropical Creatures Part 1 — habitats files | Install after the core. Enable the EGO patch only if its requirement is installed and the patch is intended for your version. |
| 8 | Other creature add-ons | Any separate tropical creature or coastal placement add-ons, including the coastal palm add-on if used | Check for duplicate placements or assets with the tree and creature habitat files. |
| 9 | Pirate equipment and outfit sources | Blood Horker Pirates, its Outfit Expansion if used, Casual Pirate Outfit, Dead Man’s Dread outfits, and Pirates Wield Cutlasses | These are source mods for the distribution add-ons below. Follow each source mod’s own requirements. |
| 10 | Tides of Vyn SPID distributions | Blood Horker pirate outfit distribution, expansion distribution, casual pirate outfit distribution, Dead Man’s Dread distribution, and cutlass distribution | Install after their corresponding outfit or weapon sources. Keep only the distributions for source mods you actually use. |
| 11 | Pirate loot and drinks | Pirate Pocket Loot and TOV Pirate Drinks | Install after any required item or leveled-list frameworks. Check the mod pages for conflicts with other loot or naming edits. |
| 12 | Coastal notice boards | Coastal Notice Boards — quest-only edition | Install after its stated requirements. Confirm the quest-only version is the one you intend to use. |
| 13 | Seafarer loading screens | Seafarer Loading Screens | Install after Enderal and any loading-screen framework or replacer it requires. Check that only one mod replaces the same loading-screen files. |
| 14 | Compatibility patches | Tides of Vyn patches for the exact mods and versions installed | Patches should generally load after the plugins they patch. Follow the patch author’s instructions when they specify a different position. |
| 15 | Final conflict review | Check Vortex conflicts, plugin warnings, and required masters | Resolve missing masters and deliberate file conflicts before launching. |

## Plugin sorting notes

The table above is an **installation sequence**, not a guaranteed `.esp` / `.esm` / `.esl` order. Plugin order can vary with the exact versions and patches in your setup.

- Use the source mod’s listed requirements and load-order instructions first.
- Sort plugins with LOOT where supported, then review any warnings and patch instructions.
- Keep a compatibility patch after the plugins it patches unless its author says otherwise.
- Do not assume that Vortex’s file conflict rules and plugin load order are the same thing. Review both.
- Do not include optional add-ons or patches unless their required source mods are installed.
- After changing the order, test from a backup save or a new test profile before continuing a main playthrough.

## Suggested Vortex profile sections

For a readable Vortex mod list, use separators like these:

1. Enderal SE Base and Utilities
2. Environment and Tropical Trees
3. Tropical Creatures — Requirements
4. Tropical Creatures — Tides of Vyn
5. Pirate Outfits and Weapons — Requirements
6. Pirate Distributions
7. Pirate Loot and Drinks
8. Coastal Quests and Notices
9. Loading Screens
10. Tides of Vyn Patches

## Release checklist

- [ ] Enderal SE launches to the main menu.
- [ ] No enabled plugin reports a missing master.
- [ ] The selected tree replacer is active and does not block the opening route.
- [ ] Tropical creatures appear in their intended habitat areas.
- [ ] Pirate outfit and weapon distributions use their required source mods.
- [ ] Coastal notice-board quests appear and their targets can be reached.
- [ ] Collectibles can be gathered in the tested areas.
- [ ] No startup crash or severe camera issue occurs in the test route.
- [ ] The exact tested mod versions and game runtime are recorded below.

## Tested setup

Fill this in for each published release so users can reproduce the setup.

| Field | Tested value |
| --- | --- |
| Tides of Vyn release | To be completed |
| Enderal SE version / runtime | To be completed |
| Mod manager | Vortex |
| Test date | To be completed |
| Notes | To be completed |

If your collection includes a complete `plugins.txt` or Vortex export, add it as a separate file and link it here. That lets this guide distinguish a verified plugin order from the general installation sequence above.
