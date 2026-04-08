extends Area2D
## BuildingArea - 地图上可交互的建筑以及空地建造槽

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

const _ACTION: Dictionary = {
	BuildingType.HOUSE:       "house",
	BuildingType.FARM:        "farm",
	BuildingType.LUMBER_CAMP: "lumber_camp",
	BuildingType.MINE:        "mine",
	BuildingType.FISHING_HUT: "fishing_hut",
}

## 建筑产出（每 tick 产出量，tick 频率由 GameManager 控制）
const _YIELD_PER_TICK: Dictionary = {
	BuildingType.FARM:        { "wheat":  4.0, "rice": 4.0, "corn": 4.0 },
	BuildingType.LUMBER_CAMP: { "wood":  5.0 },
	BuildingType.MINE:		{ "stone": 4.0 },
	BuildingType.FISHING_HUT: { "fish":  5.0 },
}

## 建筑场景路径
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
	BuildingDetail.show_for_building(self, _building_id, _building_level)

# ─── 建造完成回调（由 BuildMenu 直接调用）─────────────────────
func on_build_complete(building_id: String) -> void:
	_building_id = building_id
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.disabled = true
	if _empty_visual:
		_empty_visual.queue_free()
		_empty_visual = null

## 由 BuildingDetail 调用升级
func set_building_level(new_level: int) -> void:
	_building_level = new_level

## 由 BuildingDetail 调用拆除
func dismantle() -> void:
	_building_id = ""
	_building_level = 1
	for child in get_children():
		if not (child is CollisionShape2D or child is CollisionPolygon2D):
			child.queue_free()
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.disabled = false

func _on_tick(_day: int, _hour: int) -> void:
	if _building_id == "":
		return
	var btype: BuildingType = building_type
	if btype in _YIELD_PER_TICK:
		var yields: Dictionary = _YIELD_PER_TICK[btype]
		for resource_type in yields.keys():
			var amount: float = yields[resource_type] * _building_level
			ResourceManager.add_resource(resource_type, int(amount))
