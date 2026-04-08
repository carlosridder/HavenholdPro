extends CanvasLayer
## BuildMenu - 点击空地时弹出的建造选择面板

@onready var _backdrop: ColorRect  = $Backdrop
@onready var _grid: GridContainer  = $Panel/VBox/Grid
@onready var _close_btn: Button    = $Panel/VBox/TitleRow/CloseBtn

const BUILDINGS: Array[Dictionary] = [
	{"id": "house",       "name": "住宅",     "desc": "人口上限 +2",      "cost": {"wood": 10, "stone": 5}},
	{"id": "farm",        "name": "农田",     "desc": "种植粮食作物",      "cost": {"wood": 5}},
	{"id": "lumber_camp", "name": "伐木场",   "desc": "自动生产木材",      "cost": {"wood": 15, "stone": 10}},
	{"id": "mine",        "name": "矿场",     "desc": "自动开采石料",      "cost": {"wood": 10, "stone": 20}},
	{"id": "fishing_hut", "name": "捕鱼小屋", "desc": "自动捕鱼",          "cost": {"wood": 12}},
	{"id": "warehouse",   "name": "仓库",     "desc": "资源上限 +50",     "cost": {"wood": 20, "stone": 15}},
	{"id": "inn",         "name": "旅馆",     "desc": "招募旅客为伙伴",    "cost": {"wood": 30, "stone": 20}},
]

const _RES_ICON: Dictionary = {
	"wood": "木", "stone": "石", "tech_points": "科技", "food": "食物",
}

const BUILDING_NAMES: Dictionary = {
	"house": "住宅", "farm": "农田", "lumber_camp": "伐木场",
	"mine": "矿场", "fishing_hut": "捕鱼小屋", "warehouse": "仓库", "inn": "旅馆",
}

var _current_slot: Node = null

func _ready() -> void:
	visible = false
	_close_btn.pressed.connect(hide_menu)
	_backdrop.gui_input.connect(_on_bg_click)

# ─── 公共接口 ───────────────────────────────────────────────

func show_for_slot(slot: Node) -> void:
	_current_slot = slot
	_refresh_cards()
	visible = true

func hide_menu() -> void:
	visible = false
	_current_slot = null

func get_building_name(building_id: String) -> String:
	return BUILDING_NAMES.get(building_id, building_id)

# ─── 卡片生成（数据驱动，保留在脚本）─────────────────────────

func _refresh_cards() -> void:
	for child in _grid.get_children():
		child.queue_free()
	for bdata: Dictionary in BUILDINGS:
		_grid.add_child(_make_card(bdata))

func _make_card(bdata: Dictionary) -> PanelContainer:
	var can_afford: bool = ResourceManager.can_afford(bdata["cost"])

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(200, 95)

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
	style.content_margin_top    = 10.0
	style.content_margin_bottom = 10.0
	card.add_theme_stylebox_override("panel", style)

	if can_afford:
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_entered.connect(_on_card_hover.bind(card, style))
		card.mouse_exited.connect(_on_card_unhover.bind(card, style))
		card.gui_input.connect(_on_card_click.bind(bdata))
	else:
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	var name_lbl := Label.new()
	name_lbl.text = bdata["name"]
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color",
		Color(0.95, 0.90, 0.75) if can_afford else Color(0.48, 0.46, 0.40))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = bdata["desc"]
	desc_lbl.add_theme_font_size_override("font_size", 11)
	desc_lbl.add_theme_color_override("font_color",
		Color(0.65, 0.63, 0.56) if can_afford else Color(0.36, 0.35, 0.32))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(desc_lbl)

	var cost_parts: Array[String] = []
	for res: String in bdata["cost"].keys():
		var icon: String = _RES_ICON.get(res, res)
		var need: int = bdata["cost"][res]
		var have: int = ResourceManager.get_resource(res)
		cost_parts.append(icon + " " + str(have) + "/" + str(need))
	var cost_lbl := Label.new()
	cost_lbl.text = "  ".join(cost_parts)
	cost_lbl.add_theme_font_size_override("font_size", 12)
	cost_lbl.add_theme_color_override("font_color",
		Color(0.70, 0.88, 0.60) if can_afford else Color(0.82, 0.38, 0.32))
	cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(cost_lbl)

	return card

func _on_card_hover(card: PanelContainer, style: StyleBoxFlat) -> void:
	style.bg_color     = Color(0.28, 0.22, 0.14)
	style.border_color = Color(0.90, 0.68, 0.28)
	card.add_theme_stylebox_override("panel", style)

func _on_card_unhover(card: PanelContainer, style: StyleBoxFlat) -> void:
	style.bg_color     = Color(0.20, 0.16, 0.11)
	style.border_color = Color(0.55, 0.44, 0.28)
	card.add_theme_stylebox_override("panel", style)

func _on_card_click(event: InputEvent, bdata: Dictionary) -> void:
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not ResourceManager.can_afford(bdata["cost"]):
		return
	if not ResourceManager.spend_resources(bdata["cost"]):
		return
	if _current_slot and _current_slot.has_method("on_build_confirmed"):
		_current_slot.on_build_confirmed(bdata["id"])
	hide_menu()

func _on_bg_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_menu()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide_menu()
		get_viewport().set_input_as_handled()
