extends Area2D
## ResourceSpot - 地图上可手动采集的资源点（水域/森林/岩石/科技）

signal gathering_started(spot_type: int)
signal gathering_stopped(spot_type: int)

enum SpotType { WATER, FOREST, ROCK, TECH }

@export var spot_type: SpotType = SpotType.WATER

const _YIELD_PER_TICK: Dictionary = {
	SpotType.WATER:  { "fish":         5.0 },
	SpotType.FOREST: { "wood":         3.0 },
	SpotType.ROCK:   { "stone":        3.0 },
	SpotType.TECH:   { "tech_points":  1.0 },
}

const _TOOLTIP_IDLE: Dictionary = {
	SpotType.WATER:  { "title": "水域",   "body": "点击开始捕鱼" },
	SpotType.FOREST: { "title": "森林",   "body": "点击开始伐木" },
	SpotType.ROCK:   { "title": "岩石",   "body": "点击开始采石" },
	SpotType.TECH:   { "title": "研究室", "body": "点击开始科研" },
}

const _ACTION: Dictionary = {
	SpotType.WATER:  "fish",
	SpotType.FOREST: "harvest",
	SpotType.ROCK:   "mine",
	SpotType.TECH:   "research",
}

var _is_gathering: bool = false

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	GameManager.action_interrupted.connect(_on_action_interrupted)

# ─── 鼠标提示 ───────────────────────────────────────────────

func _on_mouse_entered() -> void:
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
			if _is_gathering:
				_stop_gathering()
			else:
				_start_gathering()
		MOUSE_BUTTON_RIGHT:
			if _is_gathering:
				_stop_gathering()

# ─── 采集逻辑 ───────────────────────────────────────────────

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
