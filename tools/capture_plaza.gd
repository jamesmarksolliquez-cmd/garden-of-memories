extends Node
## Isolates the plaza view: captures with and without the HUD, and prints
## exactly where the player and each NPC are on screen.

const OUT_DIR := "res://documentation/screenshots_preview/"

func _ready() -> void:
	SaveSystem.set_save_directory_override("user://preview_saves")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.current_location = "garden"
	GameState.player_position = Vector2(1224, 790)
	GameState.outdoor_position = Vector2(1224, 790)
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().create_timer(0.6).timeout
	var p = game.player
	p.global_position = Vector2(1224, 790)
	p.camera.reset_smoothing()
	await get_tree().create_timer(0.4).timeout

	print("player world=", p.global_position, " screen=", p.get_screen_transform().origin)
	for obj in game.world_objects:
		if str(obj.get("kind", "")) == "npc":
			print("npc ", obj.id, " world=", obj.position)

	# With HUD
	await _snap("_plaza_hud.png")

	# Without HUD
	game.hud.visible = false
	await _snap("_plaza_nohud.png")

	# Hide NPCs to confirm what the centre figure is
	for obj in game.world_objects:
		if str(obj.get("kind", "")) == "npc" and is_instance_valid(obj.get("visual")):
			obj.visual.visible = false
	await _snap("_plaza_npcs_hidden.png")
	get_tree().quit(0)

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT_DIR + filename)
	print("saved " + filename)
