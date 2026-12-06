# GAMMAGLYPH Changelog

## v2.1

### ADDITIONS

- Added Tenna & The Roaring Knight fights
- Added a progression system - to unlock a boss, you need to beat the previous one first
- Added in-game achievements
- [NEWGROUNDS] Added cloud saving support
- [DEVELOPERS] Added a debug menu to test out new features more easily
- [DESKTOP] Added full Discord RPC support
- [ANDROID] Added Google Play Games integration (for whenever the Google Play version releases)
- Added a new web release of the game (stable + nightly available)
- Added in-game translation support

### CHANGES

- Made the game's UI look a lot cleaner by not having dedicated images for static menus (e.g. credits)

### REMOVALS

- Removed some unused textures (more may be removed in the future)

### BUGFIXES

- Fixed Jackenstein's name being cut off in the fight select screen
- Fixed a bug where closing a textbox also triggers the menu navigation system to press the currently selected button (causing the textbox to appear again)
- Added back the dark fountain background in King's fight
- Fixed the pause button on mobile
- Fixed some speech bubble "quotes" not fitting the speech bubbles they were assigned (by scaling down the text)
- Fixed "no character" dialogue blips not playing

## v2.0

### ADDITIONS

- Added Spamton NEO fight
- Rewrote the entire game from Scratch/PenguinMod into HaxeFlixel
- [NEWGROUNDS] Added new medals to collect
- Added "Reset Player Data" button in settings menu
- Added game launches in stats menu
- Added full gamepad support
- Added Soul damage indicator
- Added the ability to skip dialogue
- Added the ability to skip the splash screen
- Added a "Quit" button in the title screen (for desktop players only)
- Added builds and support for:
  - Windows
  - macOS (no codesigning)
  - Linux
  - iOS (no codesigning - requires sideloading)
  - Android (requires sideloading)
  - Web (Standard / Newgrounds)
- Added new title screen song "With Hope Crossed On Our Hearts"
- Added a mobile HUD for better UX in fights

### CHANGES

- Replaced Mad Mew Mew with Pink
- Replaced the Queen sprite in the fight select screen with the one where she is sitting down with her drink in her hand
- Moved the second row of buttons up in the fight select screen to make space for page switching buttons (once Chapter 6 comes out)
- Made the stats menu accessible through the settings menu
- Reworked the (dialogue) text engine & other code cleanup
- Replaced "A CYBER'S WORLD?" with "Pandora Palace" before Queen's fight
- Made Queen's boot attack much more friendly for the player
- Changed battle system so the player is unable to have more than 90 HP.
- Made the wheel much more unpredictable

### REMOVALS

- Removed the leaderboard feature from all non-Newgrounds builds
  - Subsequently removed the custom username system

### BUGFIXES

- Fixed Kris sprite in fights (now uses the correct idle sword animation)
- Reworked hitboxes so they take you to the original room position instead of freezing the whole browser (I genuinely have no clue how to code hitboxes...)
- Fixed the buttons in the settings menu
- Fixed Queen's room not showing up before her fight
- Fixed a dialogue entry before the Jevil fight
- Fixed some minor timing issues
- Fixed Queen's heads attack not playing sound effects properly

## v1.11

- Fixed [[SECRET]] button not showing “selected” costume when holding down LMB over it
- Added Queen boss fight
- Added a background to pre-king fight
- Changed “CRITICAL STRIKE” and “SABOTAGE HEAL” attacks to deal 20% of the enemy’s original health instead of the hardcoded 700 HP and 140 HP
- Added new “Stomp”, “Exploding Head”, and “Acid” attacks (more coming soon… maybe?)

## v1.10

- Added better account handling
- Fixed King's speech bubbles
- Fixed "The Circus" so that it loops (near-) perfectly

## v1.09

- Finished Stats menu
- Added a global leaderboard (per-browser)
- Added an "accounts" system (no personal info collected)

## v1.08

- Fixed "Soul Inversion" so it actually toggles your controls
- Added a new "diamond-target" attack
- Made wheel appear more often
- Added a new "Stats" button in the main menu
- Added a way to clear save data
- Made "MAGIC" button add 90 HP instead of setting it to 90
- Made "MAGIC" button play the healing SFX

## v1.07

- Added Jevil voice clips
- Made the dialogue more authentic

## v1.06

- Added 5 second timer to auto-close speech bubbles
- Made the "Chaos Ring" attack larger

## v1.05

- New Jevil fight
- 2 new attacks: Chaos Ring & Scythe
- Added speech bubbles in fights

## v1.04

- Fixed missing dialog box in King fight

## v1.03

- Added Android support
- Added click to move
- Made buttons easier to click on the “Game Over” screen

## v1.02

- Fixed bug where the soul appears under the battle buttons
- Added a new “wavy” spears attack
- Added game version to main menu
- and other smaller changes I may have missed…

## v1.01

- Fixed a bug where ACTing would result in the fight randomly stopping.

Source code released under the filename `GAMMAGLYPH.pmp`

## v1.0

The game released. That’s all I have to say lol.
