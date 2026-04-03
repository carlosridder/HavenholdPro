extends Node
## GameManager - Core game state and flow controller

signal building_selected(building)
signal resource_changed(resource_type, amount)
signal partner_hired(partner)
signal game_state_changed(state)

enum GameState { IDLE, BUILDING, HARVESTING, RESEARCHING }

var current_state: GameState = GameState.IDLE
var selected_building: Node = null
var current_action: String = ""

func _ready() -> void:
	pass

func select_building(building: Node) -> void:
	selected_building = building
	building_selected.emit(building)

func set_game_state(state: GameState) -> void:
	current_state = state
	game_state_changed.emit(state)

func hire_partner(partner_data: Dictionary) -> void:
	partner_hired.emit(partner_data)

func can_perform_action(action: String) -> bool:
	return current_state == GameState.IDLE

func start_action(action: String) -> bool:
	if not can_perform_action(action):
		return false
	current_action = action
	match action:
		"build": set_game_state(GameState.BUILDING)
		"harvest": set_game_state(GameState.HARVESTING)
		"research": set_game_state(GameState.RESEARCHING)
	return true

func finish_action() -> void:
	current_action = ""
	set_game_state(GameState.IDLE)
