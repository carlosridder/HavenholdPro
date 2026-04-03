extends SceneTree
## Scene builder — run: timeout 60 godot --headless --script scenes/build_building.gd

func _initialize() -> void:
	var root := Area2D.new()
	root.name = "Building"

	# SCRIPT
	root.set_script(load("res://scripts/building.gd"))

	# Add Sprite2D for visual
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	root.add_child(sprite)

	# Add CollisionShape2D
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(64, 64)
	collision.shape = shape
	root.add_child(collision)

	# SAVE
	_set_owners(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/building.tscn")
	print("Saved: res://scenes/building.tscn")
	quit(0)

func _set_owners(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		if c.scene_file_path.is_empty():
			_set_owners(c, owner)
