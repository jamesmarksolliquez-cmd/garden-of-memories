extends Node
## Captures the new compact Water Station at several real fill levels
## (0/50, 10/50, 20/50, 30/50, 40/50, 50/50) in the live game view.
## Run:  godot --path . res://tools/capture_water_station.tscn

const OUT_DIR := "res://documentation/screenshots/"

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("ws_capture_" + str(OS.get_process_id())))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(8)
	game.hud._close_modal()
	# Park the player just below the station so it sits in the middle of the view.
	game.player.global_position = Vector2(827, 560)
	game.player.camera.reset_smoothing()
	await _wait_frames(6)

	for entry in [[0, "ws_new_0.png"], [10, "ws_new_10.png"], [20, "ws_new_20.png"], [30, "ws_new_30.png"], [40, "ws_new_40.png"], [50, "ws_new_50.png"]]:
		GameState.water_station_water = int(entry[0])
		game._refresh_water_station_visual()
		await _wait_frames(4)
		await _snap(entry[1])

	# Close-up crop around the station at 50/50 and 20/50.
	GameState.water_station_water = 50
	game._refresh_water_station_visual()
	await _wait_frames(4)
	var st: Vector2 = game.water_station.global_position
	var cam: Vector2 = game.player.camera.get_screen_center_position()
	var origin := Vector2i(int(st.x - cam.x + 640 - 130), int(st.y - cam.y + 360 - 150))
	await _snap_region(origin, Vector2i(260, 230), "ws_new_50_zoom.png")
	GameState.water_station_water = 0
	game._refresh_water_station_visual()
	await _wait_frames(4)
	await _snap_region(origin, Vector2i(260, 230), "ws_new_0_zoom.png")

	game.free()
	await _wait_frames(2)
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	AudioManager.music_player.stream = null
	AudioManager.sfx_player.stream = null
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(OUT_DIR + filename)
	if err == OK:
		print("Captured: " + filename)
	else:
		push_error("Failed to save screenshot: " + filename)

func _snap_region(origin: Vector2i, size: Vector2i, filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var region := img.get_region(Rect2i(origin, size))
	var err := region.save_png(OUT_DIR + filename)
	if err == OK:
		print("Captured: " + filename)
	else:
		push_error("Failed to save screenshot: " + filename)
