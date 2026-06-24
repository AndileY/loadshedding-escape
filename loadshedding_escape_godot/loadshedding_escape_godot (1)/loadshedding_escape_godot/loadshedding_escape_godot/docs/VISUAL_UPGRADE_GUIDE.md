# Visual Upgrade Guide - Loadshedding Escape

## What changed in this version

This upgraded version was modified to reflect the pixel-art look established by the project reference images.

### 1. Menu screen
- The main menu now uses the generated **pixel-art title screen** as the background.
- This gives the project a much stronger first impression and a more polished identity.

### 2. In-game presentation
The gameplay scene was updated to better match the style boards:
- dark industrial floor tiles
- stronger wall and panel styling
- generator-room glow and signage
- gate and access panel styling
- more polished drones with red scan cones
- better item rendering for keycards, batteries, first aid, and data drives
- player flashlight lighting effect
- more atmospheric darkness and edge vignette

### 3. UI direction
The HUD layout was cleaned up to better match the UI board:
- separated top information panel and objective panel
- better battery and health presentation
- cleaner bottom prompt display
- improved pause / win / lose overlays

## Files added for reference

These files are included to guide further development:

- `docs/reference/pixel_art_asset_sheet.png`
- `docs/reference/environment_tiles_and_props.png`
- `docs/reference/ui_hud_screen_flow.png`
- `docs/reference/style_reference_gameplay.png`

## Important implementation note

The current upgrade uses **stylized code-based rendering** inside `scripts/Main.gd`.

That means the visuals are improved without requiring a full custom sprite pipeline yet.
This is useful for student teams because:

- it keeps the project easier to understand
- it avoids a heavy art-production workflow too early
- it gives you a polished prototype look that can still be extended

## Best next improvements for your team

If you want to push this project further, do these in order:

### Priority 1
1. Replace code-drawn player and drone with proper sprite sheets.
2. Convert the environment into a real **TileMap**.
3. Add sprite animation for player walking and drone hover.

### Priority 2
4. Add flickering lights and animated generator panels.
5. Add a minimap UI.
6. Add sound ambience and background music.

### Priority 3
7. Split the game into separate scenes:
   - Player
   - Drone
   - Generator
   - HUD
   - Main menu
8. Add a second level or difficulty mode.

## Suggested presentation wording

You can explain the upgrade like this in class:

> The prototype was visually upgraded from a simple block-out version into a stylized pixel-art presentation. The new direction uses a dark industrial palette, generator lighting, improved UI layout, warning signage, access systems, and drone security visuals to better support the loadshedding survival theme. The implementation remains manageable for a student team because the game logic stays simple while the presentation quality is significantly improved.

