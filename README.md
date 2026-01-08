# 🐙 Poulpito

**Poulpito** is an underwater arcade mobile game developed with **Godot 4.2**, featuring a charming octopus navigating through oceanic challenges. The game combines classic arcade mechanics with spell-based abilities and multiple game modes.

![Godot](https://img.shields.io/badge/Godot-4.2-blue?logo=godot-engine)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Mobile-green)
![Version](https://img.shields.io/badge/Version-3.3-orange)

---

## 🎮 Game Overview

Take control of an octopus in this fast-paced, reflex-based game. Navigate through underwater environments, avoid enemies, collect power-ups, and climb the global leaderboards.

### Game Modes

| Mode | Description |
|------|-------------|
| **Classic** | Main arcade mode with spells and power-ups. Survive as long as possible and beat your high score. |
| **Spelless** | Pure skill challenge — no abilities, just reflexes. |
| **Adventure** | Story-driven mode with boss fights and health-based progression. |

---

## ✨ Features

### 🦑 Player Abilities (Spells)
The octopus can use four unique abilities with cooldown management:

- **🫧 Shoot** — Fire ink bullets at enemies
- **🛡️ Shield** — Temporary invulnerability
- **💨 Dash** — Quick directional movement
- **🧲 Magnet** — Attract nearby collectibles

### 👾 Enemies
A variety of sea creatures challenge your survival:
- **Jellyfish** — Classic obstacle
- **Sharks** — Fast and dangerous
- **Snakes** — Tricky movement patterns  
- **Turtles** — Slow but sturdy

### 🏆 Boss Fights (Adventure Mode)
Epic encounters with unique boss entities:
- Archer, Coloss, Fish Bomb, Fish Boss, Lancier, Mage, Sword

### 🎁 Power-ups & Bonuses
- **Bomb** — Area damage
- **Clock** — Slow down time
- **Double** — Score multiplier
- **Nuke** — Clear the screen
- **Upgrade** — Enhanced spell abilities

---

## 🛠️ Technical Stack

### Engine & Language
- **Godot 4.2** (GDScript)
- Optimized for **mobile devices** (portrait orientation)
- Custom **state machine** architecture for game logic

### Project Architecture
```
Poulpito/
├── addons/              # Third-party plugins (Quiver suite)
│   ├── quiver_analytics/
│   ├── quiver_leaderboards/
│   └── quiver_player_accounts/
├── assets/              # Fonts, icons, music, themes, videos
├── common/              # Shared scripts, shaders, UI components
│   ├── scripts/         # GameVariables, StateMachine, Analytics
│   └── shaders/         # Visual effects (blink shader)
├── entities/            # Game objects
│   ├── bosses/          # Boss entities & manager
│   ├── mobs/            # Enemy types
│   ├── pickables/       # Coins & bonuses
│   ├── player/          # Octopus controller
│   └── spells/          # Ability implementations
├── scenes/              # Game scenes & UI
│   ├── gamemode/        # Classic, Spelless, Adventure modes
│   └── ui/              # Menus, HUD, transitions
└── android/             # Android build configuration
```

### Key Systems

| System | Description |
|--------|-------------|
| **State Machine** | Manages game states and transitions |
| **Boss Manager** | Coordinates boss encounters in Adventure mode |
| **Pickable Manager** | Spawns and manages collectibles |
| **Custom Analytics** | Tracks player behavior and game metrics |

### Integrations
- **[Quiver](https://quiver.dev)** — Backend services:
  - Player accounts & authentication
  - Global leaderboards
  - Analytics & consent management

---

## 📱 Platform Support

- **Primary**: Android (mobile)
- **Input**: Touch controls with keyboard/gamepad fallback
- **Display**: 720×1300 viewport (portrait), responsive scaling

---

## 🚀 Getting Started

### Prerequisites
- [Godot 4.2](https://godotengine.org/download) or later

### Running the Project
1. Clone this repository
2. Open the project in Godot Engine
3. Press **F5** to run the game

### Building for Android
The project includes a complete Android build configuration in the `android/` directory with Gradle setup.

---

## 📊 Leaderboards

Compete globally across different game modes:
- **Classic Mode** leaderboard
- **Spelless Mode** leaderboard  
- **Adventure Mode** leaderboard

---

## 🎨 Assets

- Custom pixel art graphics
- **PixelOperator** font family
- Original underwater ambient music
- Video tutorials for game mechanics

---

## 📝 License

This project is proprietary. All rights reserved.

---

## 👤 Author

Developed as a personal mobile game project, showcasing:
- Game development with Godot 4.2
- Mobile-first game design
- Backend integration (leaderboards, analytics, accounts)
- State machine & entity-component patterns
- Multi-mode game architecture

---

*Made with 🐙 and Godot*
