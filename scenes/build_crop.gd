extends SceneTree
## Scene builder — run: timeout 60 godot --headless --script scenes/build_crop.gd

func _initialize() -> void:
	var root := Sprite2D.new()
	root.name = "Crop"

	# SCRIPT
	root.set_script(load("res://scripts/crop.gd"))

	# SAVE
	_set_owners(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/crop.tscn")
	print("Saved: res://scenes/crop.tscn")
	quit(0)

func _set_owners(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		if c.scene_file_path.is_empty():
			_set_owners(c, owner)
