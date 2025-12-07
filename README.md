# Dice Set Roller

A minimalist dice roller app with customizable face meanings. Features dark earth tones, metal-shaded dice (D6, D8, D20), and an elegant interface.

## Features

- **Three Dice Types**: D6, D8, and D20
- **Customizable Sets**: Define what each face means for different contexts
- **Long-Press to Roll**: Simple gesture-based rolling
- **Dark Theme**: Earth-toned color palette for easy viewing
- **Haptic Feedback**: Feel each roll
- **Persistent Storage**: All your sets are saved automatically

## Getting Started

1. Open `DiceSetRoller.xcodeproj` in Xcode
2. Select your development team in the Signing & Capabilities section
3. Choose a simulator or connect your iPhone
4. Press Run (⌘R)

## How to Use

1. **Create a Set**: Tap any die to create your first set
2. **Define Meanings**: Enter custom text for each face
3. **Select Active Set**: Tap a die to choose which set is active
4. **Roll**: Long-press (0.5s) a die to roll
5. **View Result**: See your result in the center modal

## Project Structure

```
DiceSetRoller/
├── Models/              # Data models
├── Views/               # SwiftUI views
├── ViewModels/          # Business logic
├── Services/            # Storage and utilities
└── Resources/           # Colors and assets
```

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## Color Palette

- Background: #1A1410
- Card Background: #2D2419
- Accent: #8B7355
- Metal: #5C5447
- Text: #E8DCC8

## Next Steps

- Add custom die icons for D8 and D20
- Implement roll history
- Add export/import for sets
- Create custom app icon
- Add sound effects (optional)

## License

Personal project - feel free to use and modify!
