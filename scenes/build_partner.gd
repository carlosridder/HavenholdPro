extends SceneTree
## Scene builder — run: timeout 60 godot --headless --script scenes/build_partner.gd

func _initialize() -> void:
	var root := CharacterBody2D.new()
	root.name = "Partner"

	# SCRIPT
	root.set_script(load("res://scripts/partner.gd"))

	# Add Sprite2D for visual
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	root.add_child(sprite)

	# Add CollisionShape2D
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = 16.0
	collision.shape = shape
	root.add_child(collision)

	# SAVE
	_set_owners(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/partner.tscn")
	print("Saved: res://scenes/partner.tscn")
	quit(0)

func _set_owners(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		if c.scene_file_path.is_empty():
			_set_owners(c, owner)
