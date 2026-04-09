extends Area2D
## BuildingArea - 空地建造槽以及已建建筑的交互区域

enum BuildingType { HOUSE, FARM, LUMBER_CAMP, MINE, FISHING_HUT, WAREHOUSE, INN, EMPTY }

@export var building_type: BuildingType = BuildingType.EMPTY

const _TOOLTIP_IDLE: Dictionary = {
	BuildingType.HOUSE:       { "title": "房屋",   "body": "点击查看详情" },
	BuildingType.FARM:        { "title": "农场",   "body": "点击查看详情" },
	BuildingType.LUMBER_CAMP: { "title": "伐木场", "body": "点击查看详情" },
	BuildingType.MINE:        { "title": "矿山",   "body": "点击查看详情" },
	BuildingType.FISHING_HUT: { "title": "渔屋",   "body": "点击查看详情" },
	BuildingType.WAREHOUSE:   { "title": "仓库",   "body": "点击查看详情" },
	BuildingType.INN:         { "title": "旅馆",   "body": "点击查看详情" },
	BuildingType.EMPTY:       { "title": "空地",   "body": "点击选择建造" },
}

const _YIELD_PER_TICK: Dictionary = {
	"farm":        { "wheat": 4.0, "rice": 4.0, "corn": 4.0 },
	"lumber_camp": { "wood":  5.0 },
	"mine":        { "stone": 4.0 },
	"fishing_hut": { "fish":  5.0 },
}

## 建筑一次性效果（每升一级触发一次，拆除时按当前等级全额撤销）
const _BUILDING_EFFECTS: Dictionary = {
	"house":     {"population_max": 2},
	"warehouse": {"_storage": 50},
}

const _BUILDING_SCENES: Dictionary = {
	"house":       "res://scenes/buildings/house.tscn",
	"farm":        "res://scenes/buildings/farm.tscn",
	"lumber_camp": "res://scenes/buildings/lumber_camp.tscn",
	"mine":        "res://scenes/buildings/mine.tscn",
	"fishing_hut": "res://scenes/buildings/fishing_hut.tscn",
	"warehouse":   "res://scenes/buildings/warehouse.tscn",
	"inn":         "res://scenes/buildings/inn.tscn",
}

var _building_id: String = ""
var _building_level: int = 1
var _empty_visual: Node2D

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	if building_type == BuildingType.EMPTY:
		_setup_empty_visual()
	TimeManager.tick.connect(_on_tick)

func _get_collision_center() -> Vector2:
	for child in get_children():
		if child is CollisionPolygon2D:
			var poly: PackedVector2Array = child.polygon
			if poly.size() == 0:
				return child.position
			var center := Vector2.ZERO
			for p in poly:
				center += p
			return child.position + center / poly.size()
		elif child is CollisionShape2D:
			return child.position
	return Vector2.ZERO

# ─── 鼠标提示 ───────────────────────────────────────────────

func _on_mouse_entered() -> void:
	if _building_id != "":
		var info_name: String = BuildMenu.get_building_name(_building_id)
		Tooltip.show_tooltip(info_name + "  Lv." + str(_building_level), "点击查看详情")
	else:
		var t: Dictionary = _TOOLTIP_IDLE[building_type]
		Tooltip.show_tooltip(t.title, t.body)

func _on_mouse_exited() -> void:
	Tooltip.hide_tooltip()

# ─── 输入处理 ───────────────────────────────────────────────

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if _building_id != "":
				_open_building_detail()
			else:
				_open_build_menu()
		MOUSE_BUTTON_RIGHT:
			if _building_id != "":
				_open_building_detail()

func _open_build_menu() -> void:
	Tooltip.hide_tooltip()
	BuildMenu.show_for_slot(self)

func _open_building_detail() -> void:
	Tooltip.hide_tooltip()
	if _building_id == "inn":
		RecruitPanel.show_panel()
	else:
		BuildingDetail.show_for_building(self, _building_id, _building_level)

# ─── 建造完成回调（由 BuildMenu 调用）──────────────────────

func on_build_confirmed(building_id: String) -> void:
	_building_id = building_id
	_building_level = 1

	if is_instance_valid(_empty_visual):
		_empty_visual.queue_free()
		_empty_visual = null

	_apply_building_effect(building_id)

	if building_id in _BUILDING_SCENES:
		var scene: PackedScene = load(_BUILDING_SCENES[building_id])
		if scene:
			var instance := scene.instantiate()
			instance.position = _get_collision_center()
			add_child(instance)

func set_building_level(new_level: int) -> void:
	_apply_building_effect(_building_id)
	_building_level = new_level

func dismantle() -> void:
	_remove_building_effect(_building_id, _building_level)
	_building_id = ""
	_building_level = 1
	for child in get_children():
		if not (child is CollisionShape2D or child is CollisionPolygon2D):
			child.queue_free()
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.disabled = false
	_setup_empty_visual()

func _apply_building_effect(building_id: String) -> void:
	if not (building_id in _BUILDING_EFFECTS):
		return
	for key: String in _BUILDING_EFFECTS[building_id]:
		var amount: int = _BUILDING_EFFECTS[building_id][key]
		if key == "_storage":
			ResourceManager.adjust_storage_limit(amount)
		else:
			ResourceManager.add_resource(key, amount)

func _remove_building_effect(building_id: String, levels: int) -> void:
	if not (building_id in _BUILDING_EFFECTS):
		return
	for key: String in _BUILDING_EFFECTS[building_id]:
		var amount: int = _BUILDING_EFFECTS[building_id][key] * levels
		if key == "_storage":
			ResourceManager.adjust_storage_limit(-amount)
		else:
			ResourceManager.remove_resource(key, amount)

# ─── 空地视觉指示器 ─────────────────────────────────────────

func _setup_empty_visual() -> void:
	var container := Node2D.new()
	container.position = _get_collision_center()
	_empty_visual = container
	add_child(container)

	var fill := Polygon2D.new()
	fill.polygon = PackedVector2Array([
		Vector2(0, -55), Vector2(100, 0), Vector2(0, 55), Vector2(-100, 0)
	])
	fill.color = Color(0.88, 0.78, 0.45, 0.08)
	container.add_child(fill)

	var outline := Line2D.new()
	outline.points = PackedVector2Array([
		Vector2(0, -55), Vector2(100, 0), Vector2(0, 55), Vector2(-100, 0), Vector2(0, -55)
	])
	outline.default_color = Color(0.88, 0.78, 0.45, 0.55)
	outline.width = 1.5
	container.add_child(outline)

# ─── 建筑生产 tick ──────────────────────────────────────────

func _on_tick(_day: int, _hour: int) -> void:
	if _building_id == "" or not (_building_id in _YIELD_PER_TICK):
		return
	var yields: Dictionary = _YIELD_PER_TICK[_building_id]
	for resource_type: String in yields.keys():
		ResourceManager.add_resource(resource_type, int(yields[resource_type] * _building_level))
