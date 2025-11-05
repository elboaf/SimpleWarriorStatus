# SimpleWarriorStatus for Turtle WoW

A lightweight Warrior status addon that displays stance and cooldown information through simple visual indicators.

## Features

- **Stance Indicator**: A horizontal bar that changes color based on your current stance
  - Battle Stance: Gold/Orange
  - Defensive Stance: Blue
  - Berserker Stance: Red
  - No Stance: Gray

- **Cooldown Indicators**: Two small squares showing cooldown status
  - **Left Square**: Death Wish / Sweeping Strikes cooldown
  - **Right Square**: Bloodrage cooldown
  - **Green**: Ready to use
  - **Gray**: On cooldown

## Installation

1. Download the `SimpleWarriorStatus.lua` file
2. Place it in your `World of Warcraft/Interface/AddOns/` folder
3. Create a folder named `SimpleWarriorStatus` and place the file inside it
4. Restart WoW or reload your UI (`/reload`)

## Usage

The addon automatically activates when you log in as a Warrior character. All three indicators are independently movable:

- **Click and drag** any indicator to reposition it on your screen
- Indicators will automatically hide for non-Warrior characters

## Slash Commands

- `/sws` or `/simplewarrior` - Show help information
- `/sws reset` - Reset all indicators to their default positions
- `/sws debug` - Show debug information about stances and cooldowns

## Default Positions

- **Stance Bar**: Center of screen
- **Death Wish**: 50 pixels left of center
- **Bloodrage**: 50 pixels right of center

## Requirements

- Turtle WoW client
- Warrior class (addon automatically hides for other classes)

## Notes

- The addon updates in real-time as your stance changes or cooldowns refresh
- Global cooldown (1.5s) is treated as "ready" for Death Wish
- All frames are clamped to screen boundaries to prevent losing them off-screen
- Minimal performance impact with efficient update intervals

## Support

For issues or suggestions, please refer to the debug information available via `/sws debug`
