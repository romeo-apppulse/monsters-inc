# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

PianoAppv2 is an iPad SwiftUI app used by a piano teacher to gamify student practice. Students are organized into teams, each team battles a monster by accumulating damage points (from practice), and a leaderboard tracks individual student scores within each battle.

## Build & Run

This is an Xcode project (no SPM or CocoaPods). Open `PianoAppv2/PianoAppv2.xcodeproj` in Xcode and build for iPad (simulator or device). There is no command-line build script.

- **Tests**: `PianoAppv2Tests/` (unit) and `PianoAppv2UITests/` (UI). Run via Xcode's Test navigator or `xcodebuild test -scheme PianoAppv2 -destination 'platform=iOS Simulator,name=iPad Pro'`.
- **Custom fonts**: SlimFont.ttf and ThickFont.ttf registered in Info.plist; the code uses `"PermanentMarker-Regular"` as the font name.

## Architecture

MVVM with JSON file persistence (no Core Data, no server).

### Models (`Models/`)
- **Monster** — base class. `StandardMonster` (has artist credit) and `MiniBoss` subclass it.
- **Team** — has a randomized HP range (minHP…maxHP). HP is rolled when a Battle is created.
- **Battle** — runtime object tying a Monster to a Team with current HP/damage. Not directly Codable — serialized via `Codable_Battle` (in `DataModels/`).
- **Student** — belongs to a team by name, tracks cumulative score.

### ViewModels (`ViewModels/`)
Each "Deck" class (`MonsterDeck`, `TeamDeck`, `BattleDeck`, `StudentDeck`) owns an array of its model, loads from JSON on init, and exposes an `archive()` method that writes back to the Documents directory.

### Persistence (`Utilities/`)
- **DataStore** — enum with the canonical list of JSON filenames and a `rotateBackups(for:)` helper that keeps `.bak1`/`.bak2` copies before each write.
- **BackupManager** — exports all four JSON files into a single versioned payload and can restore from one.
- All data lives in the app's Documents directory as plain JSON files: `monsterDeck.json`, `teamDeck.json`, `battleDeck.json`, `students.json`.

### Views (`Views/`)
- **ContentView** — root. Horizontal paging TabView with two pages: SettingsView (left) and StandardMonsterView (right).
- **StandardMonsterView** — the battle screen. Shows monster image, HP bar, leaderboard, and triggers attack logic.
- **MonsterHeaderView** — displays monster art, HP bar, and leaderboard. Tap opens AttackSheetView.
- **AttackSheetView** — modal where user picks a student and enters damage.
- **SettingsView** — form to manage teams, monsters, battles, images, and backups.

### Key Data Flow
1. `ContentView.init()` creates all four decks (each loads its JSON).
2. BattleDeck depends on MonsterDeck and TeamDeck to hydrate `Battle` objects from `Codable_Battle`.
3. After each attack, `battleDeck.archive()` and `studentDeck.archive()` persist the new state.
4. When a monster's HP is exceeded, `nextMonster()` cycles to the next monster in the deck and resets student scores for that team.

## Conventions

- Models use `ObservableObject` + `@Published` for SwiftUI binding.
- Battle uses a `Codable_Battle` DTO for serialization since it holds reference types (Monster, Team).
- Monster images are stored as files in the Documents directory; `Monster.img` is the filename.
- TeamDeck uses per-element JSON loading (manual `JSONSerialization`) to survive partially-corrupt data — other decks use standard `JSONDecoder` on the whole array.
