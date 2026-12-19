extends Node

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("g_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	for _i in range(6):
		await get_tree().process_frame
	game.hud._close_modal()

	for o in game.world_objects:
		if str(o.get("kind", "")) == "water_barrel":
			var a = o.get("visual")
			print("ANCHOR pos=", (a as Node2D).global_position)
			for ch in a.get_children():
				if ch is Sprite2D and ch.name == "StationBody":
					var spr := ch as Sprite2D
					print("BODY tex_size=", spr.texture.get_size(), " centered=", spr.centered, " offset=", spr.offset, " pos=", spr.position, " scale=", spr.scale)
				if ch is Polygon2D and ch.name == "TubeWater":
					print("TUBEWATER meta cx=", ch.get_meta("cx", 0), " cy=", ch.get_meta("cy", 0), " rx=", ch.get_meta("rx", 0), " ry=", ch.get_meta("ry", 0))
				if ch is Polygon2D and ch.name == "WaterFill":
					print("WATERFILL open_cx=", ch.get_meta("open_cx", 0), " open_cy?=", ch.get_meta("open_top", 0), " open_bottom=", ch.get_meta("open_bottom", 0), " open_rx=", ch.get_meta("open_rx", 0))
	print("G_DONE")
	get_tree().quit(0)
