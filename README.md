# Loadshedding Escape

A 2D stealth escape game built in **Godot 4** with **GDScript**.

---

## 🎮 Game Overview

**Genre:** Stealth / Escape / Survival  
**Platform:** Desktop (Windows, Linux, macOS)  
**Engine:** Godot 4.x  
**Language:** GDScript  

### Story

> *"Campus power failed. Security lockdown activated. Restore power and escape."*

You are trapped in a campus facility during a loadshedding (power outage) crisis. Security drones are patrolling the area, and the emergency exit gate is locked. Your mission is to restore power, find the keycard, and escape before your battery dies or the drones catch you.

---

## 🎯 Game Objective

| Step | Task |
|------|------|
| 1 | Activate **2 generators** to restore partial power |
| 2 | Find the **keycard** to unlock the emergency gate |
| 3 | Unlock the **emergency gate** |
| 4 | **Escape** through the gate before it's too late |

---

## 🎮 Controls

| Action | Key |
|--------|-----|
| **Move** | WASD / Arrow Keys |
| **Sprint** (drains battery) | Left Shift |
| **Interact** (activate generators / unlock gate) | E |
| **Pause** | Esc / P |
| **Restart** | R |
| **Start Game** | Enter / Space |

---

## 🎯 Game Features

| Feature | Description |
|---------|-------------|
| **Battery System** | Battery drains over time and faster when sprinting. Collect battery pickups to recharge. Game over if battery reaches 0%. |
| **Health System** | 5 hearts. Lose health when security drones touch you. Game over if health reaches 0. |
| **Security Drones** | Two drones patrol the area. They have vision cones and will chase and damage you if spotted. |
| **Generator Activation** | Interact with generators to activate them. Each generator adds +15% battery and +150 points. |
| **Keycard System** | Find the keycard to unlock the emergency exit gate. |
| **Scoring System** | Earn points for collecting items, activating generators, and escaping. |
| **Time Bonus** | Escape faster to earn a time bonus. |
| **Objective HUD** | Clear objectives, battery %, health hearts, score, timer, and generator count displayed on screen. |
| **Minimap** | Shows your position, generator locations, and keycard location. |
| **Win/Lose Conditions** | Escape through the gate to win. Lose if battery runs out or health reaches 0. |

---

## 📁 Project Structure

```
loadshedding-escape/
├── assets/
│   ├── audio/              # Sound effects
│   │   ├── collect.wav     # Item collection sound
│   │   ├── power.wav       # Generator activation sound
│   │   ├── alarm.wav       # Drone alert / danger sound
│   │   ├── door.wav        # Gate unlock sound
│   │   ├── win.wav         # Victory sound
│   │   └── lose.wav        # Game over sound
│   ├── background/         # Level backgrounds
│   │   ├── level_background.png
│   │   └── menu_title.png
│   └── sprites/            # Game sprites (player, drones, items)
├── scripts/
│   └── main.gd             # Main game script (all logic)
├── README.md               # This file
└── project.godot           # Godot project file
```

---

## 🚀 How to Run the Game

### Prerequisites
- Godot 4.x installed ([Download here](https://godotengine.org/download))

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/loadshedding-escape.git
   ```

2. **Open in Godot**
   - Launch Godot
   - Click **"Import"**
   - Select the `project.godot` file in the project folder

3. **Run the game**
   - Press **F5** or click the **"Play"** button

---

## 📸 Screenshots
<img width="1041" height="838" alt="image" src="https://github.com/user-attachments/assets/5e0de3fb-61c9-42a2-9a72-e9c69c594800" />
*Gameplay screenshot showing the player, HUD, generators, and security drones.*


---

**Made with Godot**
