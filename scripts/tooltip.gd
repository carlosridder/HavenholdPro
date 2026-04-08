extends CanvasLayer
## Tooltip - 鼠标悬停提示

@onready var _panel: PanelContainer = $Panel
@onready var _title_label: Label    = $Panel/VBox/TitleLabel
@onready var _body_label: Label     = $Panel/VBox/BodyLabel

var _visible_tooltip: bool = false

func _ready() -> void:
	hide()

func _process(_delta: float) -> void:
	if not _visible_tooltip:
		return
	var mp: Vector2 = get_viewport().get_mouse_position()
	_panel.position = mp + Vector2(14.0, 14.0)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ps: Vector2 = _panel.size
	if _panel.position.x + ps.x > vp.x:
		_panel.position.x = mp.x - ps.x - 10.0
	if _panel.position.y + ps.y > vp.y:
		_panel.position.y = mp.y - ps.y - 10.0

func show_tooltip(title: String, body: String) -> void:
	_title_label.text = title
	_body_label.text = body
	_body_label.visible = body.length() > 0
	_visible_tooltip = true
	show()

func hide_tooltip() -> void:
	_visible_tooltip = false
	hide()
