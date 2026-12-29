# COA-UpsiUI

UpsiUI for **Conquest of AzerothCore** (CoA, the 3.3.5 client, 32-bit): unit frames, action bars, chat, bags, nameplates, quest helper with map marks, damage meters, threat, combat text, cooldown and DoT bars, auction house and mailbox in one add-on.

This is an unofficial port. All the credit for the add-on goes to its authors: [UpsiUI / pfUI Octo](https://github.com/bdot89/UpsiUI) by bdot89, based on [pfUI](https://github.com/shagu/pfUI) and [pfQuest](https://github.com/shagu/pfQuest) by Shagu. Please don't report problems of this port to them.

## Install

1. Close the game completely.
2. Green button **Code > Download ZIP**, open it, and put the folder **`UpsiUI`** that is inside into `Interface\AddOns` of your CoA folder. There must be an `Interface\AddOns\UpsiUI\UpsiUI.toc`.
3. Turn off other complete interfaces (ElvUI, pfUI, Bartender ..) and pfQuest.
4. Start the game. The installer comes up at the first login; "Skip" is fine too.

Good to have: a copy of your `WTF` folder from before, with your old settings. Set the game to your screen's real resolution (Esc, Video).

**Updating:** close the game, delete the old `UpsiUI` folder, put the new one in. Your settings are kept, they are in `WTF`. A running client doesn't find new files; `/reload` isn't enough.

## Commands

- `/upsiui`: options
- `/upsiui install`: the installer again

## Made for CoA

- The menu buttons include Path to Descension and Trials.
- Quests that rise with your level are shown in lower zones too (Quest options: "Quests Rise With Your Level"; switch it off without level scaling).
- The minimap marks know CoA's eight zoom steps.

## Not here

Gear sets, OctoRank, the macro add-on (SCRM), raid maps, danger circles and the other parts made for the OctoWoW and Turtle servers. The world map stays the game's own, with quest marks and coordinates.

Some parts start switched off on a new character (damage meters, threat, combat text, cooldown bars, DoT bars, swing timer, auction house, mailbox): pick them in the installer or the options, then `/reload`. The game doesn't let an add-on's window cast or target, so cooldown icons and DoT rows only show things. The auction house buys one auction per click.

## Something is wrong

This is an early version. Type `/run ErrorHandler:Show()` in the game and open an [issue](../../issues) with that text and what you were doing.

## License

MIT, see [UpsiUI/LICENSE](UpsiUI/LICENSE). The parts taken from pfQuest and the media pack have their own license files beside them. World of Warcraft belongs to Blizzard Entertainment; this project has nothing to do with them.
