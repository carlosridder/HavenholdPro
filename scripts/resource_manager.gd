extends Node
## ResourceManager - Handles all game resources and economy

signal resource_updated(resource_type, amount, max_amount)
signal food_depleted()
signal storage_full(resource_type)

@export var max_storage: int = 100

var resources: Dictionary = {
	"wood": 0,
	"stone": 0,
	"wheat": 0,
	"rice": 0,
	"corn": 0,
	"cotton": 0,
	"meat": 0,
	"fish": 0,
	"planks": 0,
	"bread": 0,
	"tech_points": 0,
	"population": 0,
	"population_max": 2
}

var resource_limits: Dictionary = {}

func _ready() -> void:
	for key in resources.keys():
		resource_limits[key] = max_storage

func get_resource(type: String) -> int:
	return resources.get(type, 0)

func get_resource_limit(type: String) -> int:
	return resource_limits.get(type, max_storage)

func add_resource(type: String, amount: int) -> bool:
	var limit = get_resource_limit(type)
	var current = get_resource(type)
	var new_amount = min(current + amount, limit)
	resources[type] = new_amount
	resource_updated.emit(type, new_amount, limit)
	if new_amount >= limit:
		storage_full.emit(type)
	return new_amount < limit

func remove_resource(type: String, amount: int) -> bool:
	var current = get_resource(type)
	if current < amount:
		return false
	resources[type] = current - amount
	resource_updated.emit(type, resources[type], get_resource_limit(type))
	return true

func can_afford(costs: Dictionary) -> bool:
	for type in costs.keys():
		if get_resource(type) < costs[type]:
			return false
	return true

func spend_resources(costs: Dictionary) -> bool:
	if not can_afford(costs):
		return false
	for type in costs.keys():
		remove_resource(type, costs[type])
	return true

func get_total_food() -> int:
	return resources.wheat + resources.rice + resources.corn + resources.meat + resources.fish + resources.bread

func calculate_food_days() -> float:
	var total_food = get_total_food()
	var consumption = get_daily_food_consumption()
	if consumption == 0:
		return 999.0
	return float(total_food) / consumption

func get_daily_food_consumption() -> int:
	return resources.population * 10
