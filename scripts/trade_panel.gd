extends CanvasLayer
## TradePanel - 资源交易面板

@onready var _backdrop: ColorRect  = $Backdrop
@onready var _grid: GridContainer  = $Panel/VBox/Grid
@onready var _close_btn: Button    = $Panel/VBox/TitleRow/CloseBtn

const TRADES: Array[Dictionary] = [
	{"give": "wood",        "give_amt": 5,  "get": "stone",       "get_amt": 3 },
	{"give": "stone",       "give_amt": 3,  "get": "wood",        "get_amt": 5 },
	{"give": "wood",        "give_amt": 8,  "get": "fish",        "get_amt": 10},
	{"give": "fish",        "give_amt": 10, "get": "wood",        "get_amt": 8 },
	{"give": "wood",        "give_amt": 5,  "get": "wheat",       "get_amt": 8 },
	{"give": "wheat",       "give_amt": 8,  "get": "wood",        "get_amt": 5 },
	{"give": "wood",        "give_amt": 5,  "get": "rice",        "get_amt": 8 },
	{"give": "rice",        "give_amt": 8,  "get": "wood",        "get_amt": 5 },
	{"give": "stone",       "give_amt": 5,  "get": "fish",        "get_amt": 8 },
	{"give": "fish",        "give_amt": 8,  "get": "stone",       "get_amt": 5 },
	{"give": "tech_points", "give_amt": 2,  "get": "wood",        "get_amt": 15},
	{"give": "wood",        "give_amt": 15, "get": "tech_points", "get_amt": 2 },
]

const _RES_NAMES: Dictionary = {
	"wood": "木材", "stone": "石料", "fish": "鱼",
	"wheat": "小麦", "rice": "水稻", "corn": "玉米",
	"tech_points": "科技点",
}

func _ready() -> void:
	visible = false
	_close_btn.pressed.connect(hide_panel)
	_backdrop.gui_input.connect(_on_bg_click)

# ─── 公共接口 ───────────────────────────────────────────────

func show_panel() -> void:
	_refresh_cards()
	visible = true

func hide_panel() -> void:
	visible = false

# ─── 卡片生成 ───────────────────────────────────────────────

func _refresh_cards() -> void:
	for child in _grid.get_children():
		child.queue_free()
	for trade: Dictionary in TRADES:
		_grid.add_child(_make_card(trade))

func _make_card(trade: Dictionary) -> PanelContainer:
	var give_res: String  = trade["give"]
	var give_amt: int     = trade["give_amt"]
	var get_res: String   = trade["get"]
	var get_amt: int      = trade["get_amt"]
	var have: int         = ResourceManager.get_resource(give_res)
	var can_afford: bool  = have >= give_amt

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(210, 80)

	var style := StyleBoxFlat.new()
	style.bg_color     = Color(0.20, 0.16, 0.11) if can_afford else Color(0.13, 0.11, 0.09)
	style.border_color = Color(0.55, 0.44, 0.28) if can_afford else Color(0.32, 0.30, 0.26)
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left     = 6
	style.corner_radius_top_right    = 6
	style.corner_radius_bottom_left  = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left   = 12.0
	style.content_margin_right  = 12.0
	style.content_margin_top    = 8.0
	style.content_margin_bottom = 8.0
	card.add_theme_stylebox_override("panel", style)

	if can_afford:
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_entered.connect(_on_card_hover.bind(card, style))
		card.mouse_exited.connect(_on_card_unhover.bind(card, style))
		card.gui_input.connect(_on_card_click.bind(trade))
	else:
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	# 卖出行
	var give_lbl := Label.new()
	give_lbl.text = "卖  " + _RES_NAMES.get(give_res, give_res) + "  ×" + str(give_amt)
	give_lbl.add_theme_font_size_override("font_size", 13)
	give_lbl.add_theme_color_override("font_color",
		Color(0.85, 0.55, 0.35) if can_afford else Color(0.48, 0.40, 0.36))
	give_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(give_lbl)

	# 获得行
	var get_lbl := Label.new()
	get_lbl.text = "得  " + _RES_NAMES.get(get_res, get_res) + "  ×" + str(get_amt)
	get_lbl.add_theme_font_size_override("font_size", 13)
	get_lbl.add_theme_color_override("font_color",
		Color(0.55, 0.85, 0.55) if can_afford else Color(0.36, 0.46, 0.36))
	get_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(get_lbl)

	# 库存行
	var stock_lbl := Label.new()
	stock_lbl.text = "库存：" + str(have) + " / " + str(give_amt)
	stock_lbl.add_theme_font_size_override("font_size", 11)
	stock_lbl.add_theme_color_override("font_color",
		Color(0.70, 0.88, 0.60) if can_afford else Color(0.82, 0.38, 0.32))
	stock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(stock_lbl)

	return card

# ─── 交互 ───────────────────────────────────────────────────

func _on_card_hover(card: PanelContainer, style: StyleBoxFlat) -> void:
	style.bg_color     = Color(0.28, 0.22, 0.14)
	style.border_color = Color(0.90, 0.68, 0.28)
	card.add_theme_stylebox_override("panel", style)

func _on_card_unhover(card: PanelContainer, style: StyleBoxFlat) -> void:
	style.bg_color     = Color(0.20, 0.16, 0.11)
	style.border_color = Color(0.55, 0.44, 0.28)
	card.add_theme_stylebox_override("panel", style)

func _on_card_click(event: InputEvent, trade: Dictionary) -> void:
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var give_res: String = trade["give"]
	var give_amt: int    = trade["give_amt"]
	var get_res: String  = trade["get"]
	var get_amt: int     = trade["get_amt"]
	if not ResourceManager.spend_resources({give_res: give_amt}):
		return
	ResourceManager.add_resource(get_res, get_amt)
	_refresh_cards()

func _on_bg_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_panel()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide_panel()
		get_viewport().set_input_as_handled()
