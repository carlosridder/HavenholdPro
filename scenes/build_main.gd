extends SceneTree
## Scene builder — run: timeout 60 godot --headless --script scenes/build_main.gd

func _initialize() -> void:
	var root := Node2D.new()
	root.name = "Main"

	# Add IsometricMap (TileMapLayer)
	var map := TileMapLayer.new()
	map.name = "IsometricMap"
	map.set_script(load("res://scripts/isometric_map.gd"))
	root.add_child(map)

	# Add Camera2D
	var camera := Camera2D.new()
	camera.name = "Camera2D"
	camera.position = Vector2(0, 0)
	camera.zoom = Vector2(1, 1)
	root.add_child(camera)

	# Add CanvasLayer for UI
	var canvas := CanvasLayer.new()
	canvas.name = "CanvasLayer"
	canvas.layer = 1

	# Add UIManager
	var ui := Control.new()
	ui.name = "UIManager"
	ui.set_script(load("res://scripts/ui_manager.gd"))
	ui.anchors_preset = Control.PRESET_FULL_RECT
	canvas.add_child(ui)

	root.add_child(canvas)

	# SAVE
	_set_owners(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/main.tscn")
	print("Saved: res://scenes/main.tscn")
	quit(0)

func _set_owners(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		if c.scene_file_path.is_empty():
			_set_owners(c, owner)
