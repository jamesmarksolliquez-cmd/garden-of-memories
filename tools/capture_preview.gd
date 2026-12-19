extends Node
## Developer-only screenshot harness used for visual QA while overhauling art.
## Renders the live game scenes into documentation/screenshots_preview/.

const OUT_DIR := "res://documentation/screenshots_preview/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	SaveSystem.set_save_directory_override("user://preview_saves")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _wait_frames(3)

	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.expand_garden()
	GameState.unlocked_crops = ["carrot", "tomato", "potato", "strawberry", "sunflower", "rose"]
	GameState.plots[0] = {"crop": "carrot", "growth": 2, "growth_days": 2, "watered": false, "prepared": true}
	GameState.plots[1] = {"crop": "sunflower", "growth": 3, "growth_days": 3, "watered": false, "prepared": true}
	GameState.plots[2] = {"crop": "tomato", "growth": 2, "growth_days": 3, "watered": true, "prepared": true}
	GameState.plots[3] = {"crop": "rose", "growth": 4, "growth_days": 4, "watered": true, "prepared": true, "fertilized": true}
	GameState.plots[4] = {"crop": "potato", "growth": 1, "growth_days": 3, "watered": false, "prepared": true}
	GameState.plots[5] = {"crop": "strawberry", "growth": 4, "growth_days": 4, "watered": false, "prepared": true}
	GameState.plots[6] = {"crop": "", "growth": 0, "prepared": false, "fresh_soil": true}
	GameState.plots[7] = {"crop": "", "growth": 0, "prepared": false, "fresh_soil": false}

	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(5)
	if is_instance_valid(game.hud) and game.hud.has_method("_close_modal"):
		game.hud._close_modal()
		game.hud.toast_time = 0.0
		if game.hud.get("toast_label") != null:
			game.hud.toast_label.hide()
	await _wait_frames(3)

	for spot in [
		{"name": "garden_center", "pos": Vector2(820, 640)},
		{"name": "garden_beds_close", "pos": Vector2(830, 720), "zoom": 1.7},
		{"name": "garden_farmhouse", "pos": Vector2(430, 560)},
		{"name": "garden_creek", "pos": Vector2(880, 235)},
		{"name": "garden_creekbank", "pos": Vector2(790, 210), "zoom": 1.8},
		{"name": "garden_plaza", "pos": Vector2(1220, 700)},
		{"name": "garden_south", "pos": Vector2(900, 1020)},
	]:
		game.player.global_position = spot.pos
		game.player.camera.zoom = Vector2(spot.get("zoom", 1.0), spot.get("zoom", 1.0))
		game.player.camera.reset_smoothing()
		await _wait_frames(4)
		_clear_modals(game)
		await _wait_frames(2)
		await _snap(str(spot.name) + ".png")
	game.player.camera.zoom = Vector2.ONE

	# Character close-ups in different facings / held tools
	for combo in [
		{"name": "char_front", "facing": "front", "tool": "none"},
		{"name": "char_back", "facing": "back", "tool": "none"},
		{"name": "char_left", "facing": "left", "tool": "none"},
		{"name": "char_right", "facing": "right", "tool": "garden_shovel"},
	]:
		game.player.global_position = Vector2(820, 640)
		game.player.walk_direction = {"front": Vector2.DOWN, "back": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}[str(combo.facing)]
		game.player._resolve_facing_name(true)
		game.player._apply_view_pose()
		game.player.camera.reset_smoothing()
		game.player.camera.zoom = Vector2(2.2, 2.2)
		await _wait_frames(4)
		_clear_modals(game)
		await _wait_frames(2)
		await _snap(str(combo.name) + ".png")
		game.player.camera.zoom = Vector2.ONE

	game.hud.toast_time = 0.0
	game.hud.toast_label.hide()
	for b_id in ["farmhouse", "greenhouse", "shed", "market", "flower_shop"]:
		game._enter_building_immediate(b_id, Vector2.ZERO)
		game.player.camera.reset_smoothing()
		await _wait_frames(5)
		_clear_modals(game)
		await _wait_frames(2)
		await _snap(b_id + "_interior.png")

	game.free()
	await _wait_frames(2)
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	AudioManager.music_player.stream = null
	AudioManager.sfx_player.stream = null
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)

func _clear_modals(game: Node) -> void:
	if is_instance_valid(game.hud) and game.hud.is_modal_open():
		game.hud._close_modal()
	if is_instance_valid(game.hud) and game.hud.get("toast_label") != null:
		game.hud.toast_time = 0.0
		game.hud.toast_label.hide()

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
