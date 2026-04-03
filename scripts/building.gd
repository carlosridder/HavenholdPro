extends Area2D
## Building - Base class for all buildings

signal clicked(building)
signal upgraded(new_level)
signal expanded(new_capacity)

enum BuildingType { HOUSE, FARM, RESEARCH, LUMBER_CAMP, MINE, HUNTER_CAMP, FISHING_HUT, INN, KITCHEN, WORKSHOP, WAREHOUSE }
enum ProductionType { NONE, MANUAL, AUTOMATIC }

@export var building_name: String = "Building"
@export var building_type: BuildingType = BuildingType.HOUSE
@export var level: int = 1
@export var max_level: int = 5
@export var capacity: int = 1
@export var max_capacity: int = 5
@export var production_type: ProductionType = ProductionType.NONE

var assigned_partners: Array = []
var is_constructed: bool = false
var construction_cost: Dictionary = {}
var upgrade_cost: Dictionary = {}
var expansion_cost: Dictionary = {}

func _ready() -> void:
	input_event.connect(_on_input_event)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)

func construct() -> bool:
	if not ResourceManager.spend_resources(construction_cost):
		return false
	is_constructed = true
	return true

func can_upgrade() -> bool:
	return level < max_level and ResourceManager.can_afford(upgrade_cost)

func upgrade() -> bool:
	if not can_upgrade():
		return false
	if not ResourceManager.spend_resources(upgrade_cost):
		return false
	level += 1
	upgraded.emit(level)
	return true

func can_expand() -> bool:
	return capacity < max_capacity and ResourceManager.can_afford(expansion_cost)

func expand() -> bool:
	if not can_expand():
		return false
	if not ResourceManager.spend_resources(expansion_cost):
		return false
	capacity += 1
	expanded.emit(capacity)
	return true

func assign_partner(partner: Node) -> bool:
	if assigned_partners.size() >= capacity:
		return false
	assigned_partners.append(partner)
	return true

func remove_partner(partner: Node) -> bool:
	var idx = assigned_partners.find(partner)
	if idx == -1:
		return false
	assigned_partners.remove_at(idx)
	return true
