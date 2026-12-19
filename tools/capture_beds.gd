extends Node
## Renders a single bed at each growth stage so crop art can be checked.

const OUT_DIR := "res://documentation/art_sheet/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	SaveSystem.set_save_directory_override("user://preview_saves")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.unlocked_crops = ["carrot", "tomato", "potato", "strawberry", "sunflower", "rose"]
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var stages := ["carrot", "tomato", "strawberry", "sunflower"]
	for i in range(4):
		GameState.plots[i] = {"crop": stages[i], "growth": 99, "growth_days": 1, "watered": false, "prepared": true}
	game._refresh_world()
	game.player.global_position = Vector2(835, 560)
	game.player.visible = false
	game.player.camera.zoom = Vector2(2.0, 2.0)
	game.player.camera.reset_smoothing()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await _snap("beds_ripe.png")

	for i in range(4):
		GameState.plots[i] = {"crop": stages[i], "growth": 1, "growth_days": 4, "watered": true, "prepared": true}
	game._refresh_world()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await _snap("beds_growing.png")

	get_tree().quit(0)

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT_DIR + filename)
	print("saved " + filename)
