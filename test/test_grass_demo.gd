extends SceneTree
## Grass Demo Test - Captures screenshot of isometric grass map

func _initialize() -> void:
	print("Starting grass demo test...")

	# Load main scene
	var main_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(main_scene)

	# Configure camera for better view
	var camera = main_scene.get_node_or_null("Camera2D")
	if camera:
		# Position camera to see the center of the map
		camera.position = Vector2(0, -100)
		camera.zoom = Vector2(0.8, 0.8)
		print("Camera configured")

	# Wait a frame for rendering
	await create_timer(0.5).timeout

	# Take screenshot
	var screenshot_path = "screenshots/grass_demo.png"
	var dir = DirAccess.open("res://screenshots")
	if not dir:
		DirAccess.make_dir_absolute("res://screenshots")

	var image = get_root().get_viewport().get_texture().get_image()
	image.save_png(screenshot_path)
	print("Screenshot saved to: ", screenshot_path)

	# Also capture the grass tile info
	var map = main_scene.get_node_or_null("IsometricMap")
	if map:
		print("Map tile size: ", map.tile_set.tile_size)
		print("Map grid size: ", map.grid_size)

	quit(0)
