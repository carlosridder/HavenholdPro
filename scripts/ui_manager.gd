extends Control
## UIManager - Manages all UI panels and HUD

@onready var resource_sidebar = $ResourceSidebar
@onready var building_panel = $BuildingPanel
@onready var build_menu = $BuildMenu
@onready var partner_menu = $PartnerMenu
@onready var tech_menu = $TechMenu
@onready var resource_detail_menu = $ResourceDetailMenu

var current_panel: Control = null

func _ready() -> void:
	hide_all_panels()
	show_resource_sidebar()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("build_menu"):
		toggle_panel(build_menu)
	elif event.is_action_pressed("partner_menu"):
		toggle_panel(partner_menu)
	elif event.is_action_pressed("tech_menu"):
		toggle_panel(tech_menu)
	elif event.is_action_pressed("resource_menu"):
		toggle_panel(resource_detail_menu)
	elif event.is_action_pressed("ui_cancel"):
		hide_all_panels()
		show_resource_sidebar()

func hide_all_panels() -> void:
	if current_panel:
		current_panel.hide()
		current_panel = null
	building_panel.hide()
	build_menu.hide()
	partner_menu.hide()
	tech_menu.hide()
	resource_detail_menu.hide()

func show_resource_sidebar() -> void:
	resource_sidebar.show()
	update_resource_display()

func toggle_panel(panel: Control) -> void:
	if current_panel == panel:
		hide_all_panels()
		show_resource_sidebar()
	else:
		hide_all_panels()
		panel.show()
		current_panel = panel

func show_building_panel(building: Node) -> void:
	hide_all_panels()
	building_panel.show()
	building_panel.set_building(building)
	current_panel = building_panel

func update_resource_display() -> void:
	resource_sidebar.update_resources()

func update_partner_list(partners: Array) -> void:
	partner_menu.update_partner_list(partners)

func show_tech_tree(tech_data: Dictionary) -> void:
	tech_menu.display_tech_tree(tech_data)

func show_build_menu(available_buildings: Array) -> void:
	build_menu.show_available_buildings(available_buildings)
