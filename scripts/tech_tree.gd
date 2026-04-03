extends Node
## TechTree - Manages technology research and unlocks

signal tech_unlocked(tech_id)
signal research_points_generated(amount)

var technologies: Dictionary = {}
var unlocked_techs: Array[String] = []

func _ready() -> void:
	initialize_tech_tree()

func initialize_tech_tree() -> void:
	technologies = {
		"basic_farming": {
			"name": "Basic Farming",
			"cost": 50,
			"unlocks": ["farm_tier2"],
			"description": "Unlock rice and corn crops",
			"requires": []
		},
		"advanced_farming": {
			"name": "Advanced Farming",
			"cost": 150,
			"unlocks": ["cotton", "irrigation"],
			"description": "Unlock cotton and irrigation bonuses",
			"requires": ["basic_farming"]
		},
		"woodworking": {
			"name": "Woodworking",
			"cost": 75,
			"unlocks": ["workshop", "planks"],
			"description": "Unlock workshop and plank production",
			"requires": []
		},
		"masonry": {
			"name": "Masonry",
			"cost": 100,
			"unlocks": ["mine_tier2", "stone_tools"],
			"description": "Improved stone mining and tools",
			"requires": []
		},
		"cooking": {
			"name": "Cooking",
			"cost": 80,
			"unlocks": ["kitchen", "bread"],
			"description": "Unlock kitchen and food processing",
			"requires": ["basic_farming"]
		},
		"hospitality": {
			"name": "Hospitality",
			"cost": 120,
			"unlocks": ["inn", "recruitment"],
			"description": "Build inn to recruit partners",
			"requires": ["cooking"]
		},
		"storage": {
			"name": "Storage",
			"cost": 60,
			"unlocks": ["warehouse"],
			"description": "Build warehouses to increase storage",
			"requires": []
		}
	}

func can_unlock(tech_id: String) -> bool:
	if tech_id in unlocked_techs:
		return false
	if tech_id not in technologies:
		return false

	var tech = technologies[tech_id]
	for req in tech.requires:
		if req not in unlocked_techs:
			return false

	return ResourceManager.can_afford({"tech_points": tech.cost})

func unlock_tech(tech_id: String) -> bool:
	if not can_unlock(tech_id):
		return false

	var tech = technologies[tech_id]
	if not ResourceManager.spend_resources({"tech_points": tech.cost}):
		return false

	unlocked_techs.append(tech_id)
	tech_unlocked.emit(tech_id)
	return true

func is_unlocked(tech_id: String) -> bool:
	return tech_id in unlocked_techs

func get_available_techs() -> Array[String]:
	var available: Array[String] = []
	for tech_id in technologies.keys():
		if can_unlock(tech_id):
			available.append(tech_id)
	return available

func get_tech_data(tech_id: String) -> Dictionary:
	return technologies.get(tech_id, {})

func generate_research_points(manual: bool = false) -> int:
	var amount = 5 if manual else 0
	# Partners at research desk add more
	research_points_generated.emit(amount)
	return amount
