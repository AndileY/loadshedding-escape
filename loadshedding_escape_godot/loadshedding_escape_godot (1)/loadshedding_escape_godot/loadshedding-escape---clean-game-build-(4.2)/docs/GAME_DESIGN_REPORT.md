# Game Design Report: Loadshedding Escape

## 1. Game overview

**Title:** Loadshedding Escape  
**Genre:** 2D top-down survival puzzle escape game  
**Engine:** Godot 4.x  
**Platform:** Desktop  

The game is set on a campus during a sudden loadshedding blackout. The player must survive in a dark lockdown zone, collect a keycard, restore two generators, avoid security drones, open the emergency gate, and reach the exit before the torch battery dies.

## 2. Objective

The player wins by completing the following sequence:

1. Find the keycard.
2. Restart Generator A and Generator B.
3. Open the emergency gate.
4. Reach the exit zone.

The player loses if:

- The torch battery reaches zero.
- Health reaches zero after being hit by security drones.

## 3. Gameplay description and controls

The game uses top-down movement. The player explores a dark campus-like map while managing limited battery power. Sprinting helps the player move faster but drains the battery more quickly.

**Controls:**

- WASD or Arrow Keys: Move
- Shift: Sprint
- E: Interact
- P or Esc: Pause
- R: Restart
- Enter or Space: Start or replay

## 4. Core mechanics

### Battery system

The battery drains over time. Sprinting drains it faster. Battery packs restore battery power.

### Health system

The player has health. Security drones reduce health when they collide with the player.

### Enemy AI

Security drones patrol between points. If the player enters their detection radius, they chase the player.

### Collectibles

The game includes:

- Keycard
- Battery packs
- Health kit
- Evidence drives for bonus points

### Locked gate progression

The emergency gate can only be opened after the player has collected the keycard and restored both generators.

## 5. Tools and technologies used

- Godot 4.x
- GDScript
- Built-in 2D drawing functions
- Built-in UI nodes such as Label, ProgressBar, ColorRect, and CanvasLayer
- WAV sound effects generated for the prototype

## 6. Development process

The project was built as a single playable prototype. The main scene loads a script that builds the level, UI, game rules, enemies, collectibles, and audio. This makes the game easy for students to understand and modify.

Development steps:

1. Create a Godot 4 project.
2. Build a playable top-down level.
3. Add player movement and collision.
4. Add battery and health systems.
5. Add collectibles and generator interactions.
6. Add enemy patrol and chase AI.
7. Add win and lose conditions.
8. Add UI and sound effects.

## 7. Challenges and solutions

**Challenge:** Making the game achievable for students while still showing programming skill.  
**Solution:** The game uses a 2D top-down design with manageable mechanics but includes enough scripting for marks.

**Challenge:** Making the game feel original.  
**Solution:** The theme is based on loadshedding and campus lockdown, which makes it relatable and different from a generic escape game.

**Challenge:** Creating visuals without external assets.  
**Solution:** The prototype uses Godot drawing functions. Students can later replace these with sprites or tilemaps.

## 8. Assessment criteria mapping

| Criteria | How the game addresses it |
|---|---|
| Concept and Originality | Loadshedding escape theme, campus lockdown story, torch battery survival mechanic |
| Game Design | Clear objective, UI, level layout, generators, keycard, gate, exit |
| Visuals and Audio | Dark grid-based map, torch glow, enemy indicators, sound effects |
| Functionality and Gameplay | Player controls, sprint, battery, health, enemy AI, scoring, collectibles |
| Overall Execution | Stable Godot project, simple structure, scripted logic, restart and pause systems |

## 9. References and acknowledgements

For final submission, add any tutorials, asset packs, documentation, audio sources, or AI assistance used by your group.
