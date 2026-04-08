extends Area2D
## ResourceSpot - 地图上可交互的资源采集点（水域/森林/岩石）以及空地建造槽

signal gathering_started(spot_type: int)
signal gathering_stopped(spot_type: int)

enum SpotType { WATER, FOREST, ROCK, TECH, EMPTY }

@export var spot_type: SpotType = SpotType.WATER

## 每 tick（现实1秒）产出的资源量
const _YIELD_PER_TICK: Dictionary = {
	SpotType.WATER:  { "fish":  5.0 },
	SpotType.FOREST: { "wood":  3.0 },
	SpotType.ROCK:   { "stone": 3.0 },
	SpotType.TECH:   { "tech_points": 1.0 },
	SpotType.EMPTY:  {},
}

const _TOOLTIP_IDLE: Dictionary = {
	SpotType.WATER:  { "title": "水域",   "body": "点击开始捕鱼" },
	SpotType.FOREST: { "title": "森林",   "body": "点击开始伐木" },
	SpotType.ROCK:   { "title": "岩石",   "body": "点击开始采石" },
	SpotType.TECH:   { "title": "研究室", "body": "点击开始科研" },
	SpotType.EMPTY:  { "title": "空地",   "body": "点击选择建造" },
}

const _ACTION: Dictionary = {
	SpotType.WATER:  "fish",
	SpotType.FOREST: "harvest",
	SpotType.ROCK:   "mine",
	SpotType.TECH:   "research",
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

var _is_gathering: bool = false
var _is_built: bool = false
var _building_id: String = ""
var _building_level: int = 1
var _empty_visual: Node2D

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	GameManager.action_interrupted.connect(_on_action_interrupted)

	if spot_type == SpotType.EMPTY:
		_setup_empty_visual()

# ─── 鼠标提示 ───────────────────────────────────────────────

func _on_mouse_entered() -> void:
	if _is_built:
		var info_name: String = BuildMenu.get_building_name(_building_id)
		Tooltip.show_tooltip(info_name + "  Lv." + str(_building_level), "点击查看详情")
		return
	if _is_gathering:
		match spot_type:
			SpotType.WATER:  Tooltip.show_tooltip("水域",   "捕鱼中...")
			SpotType.FOREST: Tooltip.show_tooltip("森林",   "伐木中...")
			SpotType.ROCK:   Tooltip.show_tooltip("岩石",   "采石中...")
			SpotType.TECH:   Tooltip.show_tooltip("研究室", "科研中...")
	else:
		var t: Dictionary = _TOOLTIP_IDLE[spot_type]
		Tooltip.show_tooltip(t.title, t.body)

func _on_mouse_exited() -> void:
	Tooltip.hide_tooltip()

# ─── 输入处理 ───────────────────────────────────────────────

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if _is_built:
				_open_building_detail()
			elif spot_type == SpotType.EMPTY:
				_open_build_menu()
			elif _is_gathering:
				_stop_gathering()
			else:
				_start_gathering()
		MOUSE_BUTTON_RIGHT:
			if _is_gathering:
				_stop_gathering()

func _open_build_menu() -> void:
	Tooltip.hide_tooltip()
	BuildMenu.show_for_slot(self)

func _open_building_detail() -> void:
	Tooltip.hide_tooltip()
	BuildingDetail.show_for_building(self, _building_id, _building_level)

# ─── 建造完成回调（由 BuildMenu 直接调用）─────────────────────

func on_build_confirmed(building_id: String) -> void:
	_is_built = true
	_building_id = building_id
	_building_level = 1

	if is_instance_valid(_empty_visual):
		_empty_visual.queue_free()
		_empty_visual = null

	if building_id in _BUILDING_SCENES:
		var scene: PackedScene = load(_BUILDING_SCENES[building_id])
		if scene:
			add_child(scene.instantiate())

## 由 BuildingDetail 调用升级
func set_building_level(new_level: int) -> void:
	_building_level = new_level

## 由 BuildingDetail 调用拆除
func dismantle() -> void:
	_is_built = false
	_building_id = ""
	_building_level = 1
	for child in get_children():
		if not (child is CollisionShape2D or child is CollisionPolygon2D):
			child.queue_free()
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.disabled = false
	_setup_empty_visual()

# ─── 采集逻辑（非 EMPTY 类型）──────────────────────────────

func _start_gathering() -> void:
	GameManager.current_yield = _YIELD_PER_TICK[spot_type]
	if not GameManager.start_action(_ACTION[spot_type]):
		GameManager.current_yield = {}
		return
	_is_gathering = true
	TimeManager.tick.connect(_on_tick)
	gathering_started.emit(spot_type)
	_on_mouse_entered()

func _stop_gathering() -> void:
	if not _is_gathering:
		return
	_is_gathering = false
	if TimeManager.tick.is_connected(_on_tick):
		TimeManager.tick.disconnect(_on_tick)
	GameManager.finish_action()
	gathering_stopped.emit(spot_type)
	var t: Dictionary = _TOOLTIP_IDLE[spot_type]
	Tooltip.show_tooltip(t.title, t.body)

func _on_action_interrupted() -> void:
	if not _is_gathering:
		return
	_is_gathering = false
	if TimeManager.tick.is_connected(_on_tick):
		TimeManager.tick.disconnect(_on_tick)
	gathering_stopped.emit(spot_type)

func _on_tick(_day: int, _hour: int) -> void:
	var yields: Dictionary = _YIELD_PER_TICK[spot_type]
	for resource_type: String in yields.keys():
		ResourceManager.add_resource(resource_type, int(yields[resource_type]))

func _on_game_state_changed(state: int) -> void:
	if _is_gathering and state == GameManager.GameState.IDLE:
		_is_gathering = false
		if TimeManager.tick.is_connected(_on_tick):
			TimeManager.tick.disconnect(_on_tick)
		gathering_stopped.emit(spot_type)

# ─── 空地视觉指示器 ─────────────────────────────────────────

func _setup_empty_visual() -> void:
	var container := Node2D.new()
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
