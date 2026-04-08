extends CanvasLayer
## BuildingDetail - 点击已建建筑时弹出的详情面板（升级/拆除）

@onready var _backdrop: ColorRect       = $Backdrop
@onready var _title: Label              = $Panel/VBox/TitleRow/Title
@onready var _close_btn: Button         = $Panel/VBox/TitleRow/CloseBtn
@onready var _desc_label: Label         = $Panel/VBox/DescLabel
@onready var _stats_label: Label        = $Panel/VBox/StatsLabel
@onready var _cost_label: Label         = $Panel/VBox/UpgradeCostLabel
@onready var _upgrade_btn: Button       = $Panel/VBox/ButtonRow/UpgradeBtn
@onready var _dismantle_btn: Button     = $Panel/VBox/ButtonRow/DismantleBtn

const MAX_LEVEL: int = 3

const _BUILDING_INFO: Dictionary = {
	"house":       {"name": "住宅",     "desc": "提供居住空间，增加人口上限。"},
	"farm":        {"name": "农田",     "desc": "种植粮食作物，持续产出食物。"},
	"lumber_camp": {"name": "伐木场",   "desc": "自动砍伐周边树木，持续产出木材。"},
	"mine":        {"name": "矿场",     "desc": "开采附近岩石，持续产出石料。"},
	"fishing_hut": {"name": "捕鱼小屋", "desc": "架设渔网，自动捕鱼。"},
	"warehouse":   {"name": "仓库",     "desc": "扩大存储空间，提升所有资源上限。"},
	"inn":         {"name": "旅馆",     "desc": "接待过路旅客，定期刷新可招募的伙伴。"},
}

const _UPGRADE_COSTS: Dictionary = {
	"house":       [{"wood": 15, "stone": 10}, {"wood": 30, "stone": 20}],
	"farm":        [{"wood": 10},              {"wood": 20, "stone": 10}],
	"lumber_camp": [{"wood": 20, "stone": 15}, {"wood": 40, "stone": 30}],
	"mine":        [{"wood": 15, "stone": 25}, {"wood": 30, "stone": 50}],
	"fishing_hut": [{"wood": 18},              {"wood": 36, "stone": 15}],
	"warehouse":   [{"wood": 30, "stone": 20}, {"wood": 60, "stone": 40}],
	"inn":         [{"wood": 45, "stone": 30}, {"wood": 90, "stone": 60}],
}

const _DISMANTLE_REFUND: float = 0.5  # 拆除返还50%建造费用

var _current_slot: Node = null
var _building_id: String = ""
var _level: int = 1

func _ready() -> void:
	visible = false
	_close_btn.pressed.connect(hide_panel)
	_backdrop.gui_input.connect(_on_bg_click)
	_upgrade_btn.pressed.connect(_on_upgrade)
	_dismantle_btn.pressed.connect(_on_dismantle)

func show_for_building(slot: Node, building_id: String, level: int) -> void:
	_current_slot = slot
	_building_id = building_id
	_level = level
	_refresh()
	visible = true

func hide_panel() -> void:
	visible = false
	_current_slot = null

func _refresh() -> void:
	var info: Dictionary = _BUILDING_INFO.get(_building_id, {"name": _building_id, "desc": ""})
	_title.text = info["name"] + "  Lv." + str(_level)
	_desc_label.text = info["desc"]
	_stats_label.text = "效率：" + str(int(1.0 + (_level - 1) * 0.5 * 100)) + "%"

	if _level >= MAX_LEVEL:
		_cost_label.text = "已达最高等级"
		_cost_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.6, 1.0))
		_upgrade_btn.disabled = true
		_upgrade_btn.text = "满级"
	else:
		var cost: Dictionary = _UPGRADE_COSTS[_building_id][_level - 1]
		var can_afford: bool = ResourceManager.can_afford(cost)
		var cost_str: String = _format_cost(cost)
		_cost_label.text = "升级费用：" + cost_str
		_cost_label.add_theme_color_override("font_color",
			Color(0.7, 0.88, 0.6, 1.0) if can_afford else Color(0.82, 0.38, 0.32, 1.0))
		_upgrade_btn.disabled = not can_afford
		_upgrade_btn.text = "升级 → Lv." + str(_level + 1)

func _format_cost(cost: Dictionary) -> String:
	const ICONS: Dictionary = {"wood": "木", "stone": "石", "tech_points": "科技"}
	var parts: Array[String] = []
	for res: String in cost.keys():
		parts.append(ICONS.get(res, res) + " " + str(cost[res]))
	return "  ".join(parts)

func _on_upgrade() -> void:
	if _level >= MAX_LEVEL or _current_slot == null:
		return
	var cost: Dictionary = _UPGRADE_COSTS[_building_id][_level - 1]
	if not ResourceManager.spend_resources(cost):
		return
	_level += 1
	if _current_slot.has_method("set_building_level"):
		_current_slot.set_building_level(_level)
	_refresh()

func _on_dismantle() -> void:
	if _current_slot == null:
		return
	if _current_slot.has_method("dismantle"):
		_current_slot.dismantle()
	hide_panel()

func _on_bg_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_panel()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide_panel()
		get_viewport().set_input_as_handled()
