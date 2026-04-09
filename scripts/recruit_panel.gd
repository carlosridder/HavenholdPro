extends CanvasLayer
## RecruitPanel - 旅馆招募界面，展示当前可招募的旅客

@onready var _backdrop: ColorRect   = $Backdrop
@onready var _row: HBoxContainer    = $Panel/VBox/Row
@onready var _close_btn: Button     = $Panel/VBox/TitleRow/CloseBtn

## 每次刷新随机生成的招募候选数量
const SLOT_COUNT: int = 4

func _ready() -> void:
	visible = false
	_close_btn.pressed.connect(hide_panel)
	_backdrop.gui_input.connect(_on_bg_click)

# ─── 公共接口 ───────────────────────────────────────────────

func show_panel() -> void:
	_refresh_slots()
	visible = true

func hide_panel() -> void:
	visible = false

# ─── 槽位生成 ───────────────────────────────────────────────

func _refresh_slots() -> void:
	for child in _row.get_children():
		child.queue_free()
	for i in SLOT_COUNT:
		_row.add_child(_make_slot(i))

func _make_slot(index: int) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(130, 280)

	var style := StyleBoxFlat.new()
	style.bg_color     = Color(0.18, 0.14, 0.10)
	style.border_color = Color(0.55, 0.44, 0.28)
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left     = 8
	style.corner_radius_top_right    = 8
	style.corner_radius_bottom_left  = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left   = 10.0
	style.content_margin_right  = 10.0
	style.content_margin_top    = 10.0
	style.content_margin_bottom = 10.0
	card.add_theme_stylebox_override("panel", style)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(vbox)

	# 头像占位框
	var portrait := PanelContainer.new()
	portrait.custom_minimum_size = Vector2(96, 96)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color     = Color(0.12, 0.10, 0.08)
	portrait_style.border_color = Color(0.45, 0.36, 0.22)
	portrait_style.border_width_left   = 2
	portrait_style.border_width_right  = 2
	portrait_style.border_width_top    = 2
	portrait_style.border_width_bottom = 2
	portrait_style.corner_radius_top_left     = 6
	portrait_style.corner_radius_top_right    = 6
	portrait_style.corner_radius_bottom_left  = 6
	portrait_style.corner_radius_bottom_right = 6
	portrait.add_theme_stylebox_override("panel", portrait_style)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(portrait)

	# 问号占位符
	var question := Label.new()
	question.text = "?"
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	question.add_theme_font_size_override("font_size", 32)
	question.add_theme_color_override("font_color", Color(0.45, 0.40, 0.32))
	question.set_anchors_preset(Control.PRESET_FULL_RECT)
	question.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.add_child(question)

	# 名字占位
	var name_lbl := Label.new()
	name_lbl.text = "旅客 " + str(index + 1)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.70))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	# 角色介绍占位框
	var desc_box := PanelContainer.new()
	desc_box.custom_minimum_size = Vector2(0, 72)
	desc_box.size_flags_horizontal = Control.SIZE_FILL
	desc_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color     = Color(0.09, 0.07, 0.05)
	desc_style.border_color = Color(0.38, 0.30, 0.18)
	desc_style.border_width_left   = 1
	desc_style.border_width_right  = 1
	desc_style.border_width_top    = 1
	desc_style.border_width_bottom = 1
	desc_style.corner_radius_top_left     = 4
	desc_style.corner_radius_top_right    = 4
	desc_style.corner_radius_bottom_left  = 4
	desc_style.corner_radius_bottom_right = 4
	desc_style.content_margin_left   = 8.0
	desc_style.content_margin_right  = 8.0
	desc_style.content_margin_top    = 6.0
	desc_style.content_margin_bottom = 6.0
	desc_box.add_theme_stylebox_override("panel", desc_style)

	var desc_lbl := Label.new()
	desc_lbl.text = "介绍待完善..."
	desc_lbl.add_theme_font_size_override("font_size", 11)
	desc_lbl.add_theme_color_override("font_color", Color(0.40, 0.37, 0.30))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_box.add_child(desc_lbl)
	vbox.add_child(desc_box)

	# 招募按钮
	var btn := Button.new()
	btn.text = "招募"
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	btn.pressed.connect(_on_recruit.bind(index))
	vbox.add_child(btn)

	return card

func _on_recruit(index: int) -> void:
	# 占位：后续接入角色系统
	print("招募旅客 %d（功能待完善）" % index)

# ─── 关闭 ───────────────────────────────────────────────────

func _on_bg_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_panel()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide_panel()
		get_viewport().set_input_as_handled()
