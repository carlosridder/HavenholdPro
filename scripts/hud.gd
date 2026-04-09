extends CanvasLayer
## HUD - 左上角状态显示：天数、时间、关键资源、当前工作状态

@onready var _panel: PanelContainer        = $Panel
@onready var _time_label: Label            = $Panel/VBox/TimeLabel
@onready var _food_toggle_label: Label     = $Panel/VBox/FoodToggle
@onready var _food_detail_container: VBoxContainer = $Panel/VBox/FoodDetails
@onready var _status_label: Label          = $Panel/VBox/StatusLabel
@onready var _trade_btn: Button            = $Panel/VBox/TradeBtn

const _FOOD_NODES: Array[Dictionary] = [
	{ "key": "bread", "icon": "面包", "path": "Panel/VBox/FoodDetails/BreadLabel" },
	{ "key": "meat",  "icon": "肉类", "path": "Panel/VBox/FoodDetails/MeatLabel"  },
	{ "key": "fish",  "icon": "鱼类", "path": "Panel/VBox/FoodDetails/FishLabel"  },
	{ "key": "wheat", "icon": "小麦", "path": "Panel/VBox/FoodDetails/WheatLabel" },
	{ "key": "rice",  "icon": "水稻", "path": "Panel/VBox/FoodDetails/RiceLabel"  },
	{ "key": "corn",  "icon": "玉米", "path": "Panel/VBox/FoodDetails/CornLabel"  },
]

const _RES_NODES: Array[Dictionary] = [
	{ "key": "wood",        "icon": "木材", "suffix": "", "path": "Panel/VBox/WoodLabel"  },
	{ "key": "stone",       "icon": "石料", "suffix": "", "path": "Panel/VBox/StoneLabel" },
	{ "key": "tech_points", "icon": "科技", "suffix": "", "path": "Panel/VBox/TechLabel"  },
	{ "key": "_population", "icon": "人口", "suffix": "", "path": "Panel/VBox/PopLabel"   },
]

const _RESOURCE_NAMES: Dictionary = {
	"fish": "鱼", "wood": "木材", "stone": "石料",
	"wheat": "小麦", "rice": "水稻", "corn": "玉米",
	"meat": "肉", "bread": "面包", "tech_points": "科技点",
}

const _ACTION_NAMES: Dictionary = {
	"fish": "捕鱼中", "harvest": "伐木中", "mine": "采石中",
	"build": "建造中", "research": "研究中",
}

var _food_detail_labels: Dictionary = {}
var _resource_labels: Dictionary = {}
var _food_expanded: bool = false
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	for entry: Dictionary in _FOOD_NODES:
		var lbl: Label = get_node(entry["path"]) as Label
		_food_detail_labels[entry["key"]] = lbl
	for entry: Dictionary in _RES_NODES:
		var lbl: Label = get_node(entry["path"]) as Label
		_resource_labels[entry["key"]] = lbl

	_food_toggle_label.gui_input.connect(_on_food_toggle_input)
	_panel.gui_input.connect(_on_panel_gui_input)
	_trade_btn.pressed.connect(TradePanel.show_panel)

	TimeManager.tick.connect(_on_tick)
	ResourceManager.resource_updated.connect(_on_resource_updated)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	_refresh_all()

# ─── 拖动 ────────────────────────────────────────────────────

func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_offset = _panel.position - event.global_position
		else:
			_dragging = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		_dragging = false
		return
	if not _dragging or not (event is InputEventMouseMotion):
		return
	var new_pos: Vector2 = event.global_position + _drag_offset
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ps: Vector2 = _panel.size
	new_pos.x = clamp(new_pos.x, 0.0, vp.x - ps.x)
	new_pos.y = clamp(new_pos.y, 0.0, vp.y - ps.y)
	_panel.position = new_pos

# ─── 食物折叠 ────────────────────────────────────────────────

func _on_food_toggle_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_food_expanded = not _food_expanded
		_food_detail_container.visible = _food_expanded
		_refresh_food_label()

# ─── 信号回调 ────────────────────────────────────────────────

func _on_tick(_day: int, _hour: int) -> void:
	_refresh_time()

func _on_resource_updated(_type: String, _amount: int, _max: int) -> void:
	_refresh_resources()

func _on_game_state_changed(_state: int) -> void:
	_refresh_status()

# ─── 刷新 ────────────────────────────────────────────────────

func _refresh_all() -> void:
	_refresh_time()
	_refresh_resources()
	_refresh_status()

func _refresh_time() -> void:
	_time_label.text = TimeManager.get_time_string()

func _refresh_food_label() -> void:
	var total: int = int(ResourceManager.get_total_food())
	var arrow: String = "▼" if _food_expanded else "▶"
	_food_toggle_label.text = "食物  " + str(total) + "  " + arrow

func _refresh_food_details() -> void:
	for entry: Dictionary in _FOOD_NODES:
		var key: String = entry["key"]
		var lbl: Label = _food_detail_labels[key] as Label
		var amount: int = ResourceManager.get_resource(key)
		lbl.add_theme_color_override("font_color",
			Color(0.50, 0.52, 0.50) if amount == 0 else Color(0.70, 0.75, 0.68))
		lbl.text = "  " + entry["icon"] + "  " + str(amount)

func _refresh_resources() -> void:
	_refresh_food_label()
	_refresh_food_details()
	for entry: Dictionary in _RES_NODES:
		var key: String = entry["key"]
		var lbl: Label = _resource_labels[key] as Label
		var value: String
		match key:
			"_population":
				var pop: int = ResourceManager.get_resource("population")
				var cap: int = ResourceManager.get_resource("population_max")
				value = str(pop) + " / " + str(cap)
			_:
				value = str(ResourceManager.get_resource(key))
		lbl.text = entry["icon"] + "  " + value

func _refresh_status() -> void:
	var action: String = GameManager.current_action
	if action.is_empty():
		_status_label.text = "空闲"
		_status_label.add_theme_color_override("font_color", Color(0.70, 0.85, 0.70))
		return
	var action_name: String = _ACTION_NAMES.get(action, action)
	var yields: Dictionary = GameManager.current_yield
	if yields.is_empty():
		_status_label.text = action_name
	else:
		var parts: Array[String] = []
		for res_type: String in yields.keys():
			var res_name: String = _RESOURCE_NAMES.get(res_type, res_type)
			parts.append("+" + str(int(float(yields[res_type]))) + " " + res_name + "/s")
		_status_label.text = action_name + "  " + "  ".join(parts)
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
