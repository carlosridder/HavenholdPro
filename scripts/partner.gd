extends CharacterBody2D
## Partner - Villager/Worker character

signal assigned_to_building(building)
signal saturation_changed(new_saturation)
signal level_up(new_level)

@export var partner_name: String = "Villager"
@export var level: int = 1
@export var saturation: float = 100.0
@export var max_saturation: float = 100.0

var assigned_building: Node = null
var efficiency: float = 1.0
var is_working: bool = false

const SATURATION_CONSUMPTION_RATE: float = 2.0  # per minute
const EFFICIENCY_HIGH: float = 1.0   # >80%
const EFFICIENCY_MED: float = 0.8    # 50-80%
const EFFICIENCY_LOW: float = 0.5    # 20-50%
const EFFICIENCY_STOP: float = 0.0   # <20%

func _ready() -> void:
	update_efficiency()

func _process(delta: float) -> void:
	if is_working:
		consume_saturation(delta)

func consume_saturation(delta: float) -> void:
	var consumption = SATURATION_CONSUMPTION_RATE * delta / 60.0
	saturation = max(0.0, saturation - consumption)
	update_efficiency()
	saturation_changed.emit(saturation)

func eat_food(food_value: float) -> void:
	saturation = min(max_saturation, saturation + food_value)
	update_efficiency()
	saturation_changed.emit(saturation)

func update_efficiency() -> void:
	var ratio = saturation / max_saturation
	if ratio > 0.8:
		efficiency = EFFICIENCY_HIGH
	elif ratio > 0.5:
		efficiency = EFFICIENCY_MED
	elif ratio > 0.2:
		efficiency = EFFICIENCY_LOW
	else:
		efficiency = EFFICIENCY_STOP

func assign_to(building: Node) -> bool:
	if assigned_building != null:
		return false
	assigned_building = building
	is_working = true
	assigned_to_building.emit(building)
	return true

func unassign() -> void:
	assigned_building = null
	is_working = false

func add_experience(amount: int) -> void:
	# Simplified level up system
	if amount > 100:
		level += 1
		level_up.emit(level)

func get_efficiency_percentage() -> int:
	return int(efficiency * 100)

func get_status_text() -> String:
	var ratio = saturation / max_saturation
	if ratio > 0.8:
		return "Energized"
	elif ratio > 0.5:
		return "Content"
	elif ratio > 0.2:
		return "Hungry"
	else:
		return "Starving"
