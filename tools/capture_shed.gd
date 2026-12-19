nakaextends Node

const OUT_DIR := "res://documentation/screenshots/"

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	await get_tree().process_frame

	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.equip_tool("watering_can")
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	for _i in range(6):
		await get_tree().process_frame
	game.hud._close_modal()

	# Stand in front of the shed door, facing it (shed door at 1620,584)
	game.player.global_position = Vector2(1620, 625)
	game.player.face_toward(Vector2(1620, 584))
	game.player.camera.zoom = Vector2(1.6, 1.6)
	game.player.camera.reset_smoothing()
	for _i in range(8):
		await get_tree().process_frame
	await _snap("shed_player.png")

	game.player.camera.zoom = Vector2(0.8, 0.8)
	game.player.camera.reset_smoothing()
	for _i in range(5):
		await get_tree().process_frame
	await _snap("shed_wide.png")

	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(OUT_DIR + filename)
	if err == OK:
		print("Captured: " + filename)
	else:
		push_error("Failed to save screenshot: " + filename)
