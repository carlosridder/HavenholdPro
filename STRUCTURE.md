# Cozy Harvest

## Dimension: 2D (Isometric)

## Input Actions

| Action | Keys/Button |
|--------|-------------|
| left_click | Mouse Left Button |
| right_click | Mouse Right Button |
| ui_cancel | Escape |
| build_menu | B |
| partner_menu | P |
| tech_menu | T |
| resource_menu | R |

## Scenes

### Main
- **File:** res://scenes/main.tscn
- **Root type:** Node2D
- **Children:** TileMap (isometric map), CanvasLayer (UI), Camera2D

### Building
- **File:** res://scenes/building.tscn
- **Root type:** Area2D
- **Script:** building.gd

### Crop
- **File:** res://scenes/crop.tscn
- **Root type:** Sprite2D
- **Script:** crop.gd

### Partner
- **File:** res://scenes/partner.tscn
- **Root type:** CharacterBody2D
- **Script:** partner.gd

## Scripts

### GameManager
- **File:** res://scripts/game_manager.gd
- **Extends:** Node
- **Singleton:** Yes
- **Signals emitted:** building_selected, resource_changed, partner_hired

### ResourceManager
- **File:** res://scripts/resource_manager.gd
- **Extends:** Node
- **Singleton:** Yes
- **Signals emitted:** resource_updated, food_depleted

### Building
- **File:** res://scripts/building.gd
- **Extends:** Area2D
- **Attaches to:** Building scenes
- **Signals emitted:** clicked, upgraded, expanded
- **Signals received:** input_event -> _on_input_event

### Crop
- **File:** res://scripts/crop.gd
- **Extends:** Sprite2D
- **Signals emitted:** harvested, growth_stage_changed

### Partner
- **File:** res://scripts/partner.gd
- **Extends:** CharacterBody2D
- **Signals emitted:** assigned_to_building, saturation_changed

### UI/HUD
- **File:** res://scripts/ui_manager.gd
- **Extends:** Control
- **Attaches to:** CanvasLayer/HUD
- **Manages:** Resource sidebar, building panel, build menu, partner menu, tech tree

### IsometricMap
- **File:** res://scripts/isometric_map.gd
- **Extends:** TileMapLayer
- **Manages:** Isometric grid, building placement, resource node detection

### TechTree
- **File:** res://scripts/tech_tree.gd
- **Extends:** Node
- **Manages:** Technology unlocks, research costs

## Signal Map

- Building:clicked -> GameManager._on_building_clicked
- Building:upgraded -> ResourceManager._on_building_upgraded
- Crop:harvested -> ResourceManager._add_resource
- Partner:saturation_changed -> ResourceManager._update_food_consumption
- GameManager:building_selected -> UI/HUD._show_building_panel
- IsometricMap:tile_clicked -> GameManager._handle_tile_click

## Asset Hints

- Isometric tiles: grass, forest, mountain, water, empty lot (64x64 or 128x128)
- Buildings: house, farm, research_desk, lumber_camp, mine, hunter_camp, fishing_hut, inn, kitchen, workshop, warehouse
- Crops: wheat, rice, corn, cotton (multiple growth stages)
- Partner avatars: small character sprites
- UI icons: wood, stone, food, tech_points, population
- Resource items: meat, fish, planks, bread icons
