extends Node
## ResourceManager - Handles all game resources and economy

signal resource_updated(resource_type, amount, max_amount)
signal food_depleted()
signal storage_full(resource_type)

@export var max_storage: int = 100

var resources: Dictionary = {
	"wood": 40,
	"stone": 40,
	"wheat": 40,
	"rice": 40,
	"corn": 40,
	"cotton": 40,
	"meat": 40,
	"fish": 40,
	"planks": 40,
	"bread": 40,
	"tech_points": 0,
	"population": 1,
	"population_max": 2
}

var resource_limits: Dictionary = {}

## 食物消耗优先级（高级在前）
const _FOOD_PRIORITY: Array[String] = ["bread", "meat", "fish", "corn", "rice", "wheat"]

func _ready() -> void:
	for key in resources.keys():
		resource_limits[key] = max_storage
	TimeManager.tick.connect(_on_tick)

func _on_tick(_day: int, _hour: int) -> void:
	var needed: int = resources.get("population", 0)
	if needed <= 0:
		return
	var remaining: int = needed
	for food_type: String in _FOOD_PRIORITY:
		if remaining <= 0:
			break
		var have: int = resources.get(food_type, 0)
		if have <= 0:
			continue
		var consume: int = min(have, remaining)
		resources[food_type] -= consume
		remaining -= consume
		resource_updated.emit(food_type, resources[food_type], get_resource_limit(food_type))
	if remaining > 0:
		food_depleted.emit()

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

func adjust_storage_limit(amount: int) -> void:
	for key in resource_limits.keys():
		if key == "population" or key == "population_max":
			continue
		resource_limits[key] = max(0, resource_limits[key] + amount)
		resource_updated.emit(key, resources.get(key, 0), resource_limits[key])

func get_total_food() -> int:
	return resources.wheat + resources.rice + resources.corn + resources.meat + resources.fish + resources.bread

func calculate_food_days() -> float:
	var total_food = get_total_food()
	var consumption = get_daily_food_consumption()
	if consumption == 0:
		return 999.0
	return float(total_food) / consumption

## 每游戏分钟（现实1秒）的食物消耗量
func get_minute_food_consumption() -> int:
	return resources.get("population", 0)

## 每游戏天（1440分钟）的总消耗量
func get_daily_food_consumption() -> int:
	return get_minute_food_consumption() * 1440
