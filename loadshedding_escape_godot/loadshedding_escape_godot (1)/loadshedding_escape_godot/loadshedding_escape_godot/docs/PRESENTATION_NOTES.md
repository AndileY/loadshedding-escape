# Presentation Notes

## 10-minute game demonstration

1. Introduce the game title and concept.
2. Show the main menu and explain the story.
3. Demonstrate movement, sprinting, and battery drain.
4. Collect the keycard.
5. Restart both generators.
6. Avoid or get chased by a drone to show enemy AI.
7. Open the emergency gate.
8. Reach the exit and show the win screen.
9. Restart and briefly show the lose condition if battery or health reaches zero.

## 10-minute code and development explanation

Suggested speakers:

1. Speaker 1: Explain the game idea, objective, and assessment criteria mapping.
2. Speaker 2: Explain player movement, collision, battery, and health systems.
3. Speaker 3: Explain enemy AI, generators, locked gate, UI, and win/lose logic.

Important files to show:

- `project.godot`
- `scenes/Main.tscn`
- `scripts/Main.gd`
- `assets/audio/`

Useful code sections to discuss:

- `_handle_player_movement()`
- `_check_item_collection()`
- `_try_interact()`
- `_update_enemies()`
- `_win_game()` and `_lose_game()`
- `_draw()` and helper draw functions
