extends Node2D
class_name InteriorRoom

signal exit_requested
signal sleep_confirmed

@export var building_id := "farmhouse"
@export var room_title := "Grandpa's Farmhouse"
@export var room_size := Vector2(960, 640)
@export var spawn_position := Vector2(480, 535)
@export var exit_position := Vector2(480, 595)
@export var wall_color := Color("#ebd8b7")
@export var floor_color := Color("#c99c6b")
@export var trim_color := Color("#8b5d3b")

var interactables: Array[Dictionary] = []
var indoor_plots: Array[Node2D] = []
var _floor_tex: Texture2D = null
var _wall_tex: Texture2D = preload("res://assets/environment/interiors/wall_panel.svg")

func _floor_texture() -> Texture2D:
	var path := "res://assets/environment/interiors/floor_wood.svg"
	if building_id in ["market"]:
		path = "res://assets/environment/interiors/floor_stone.svg"
	elif building_id in ["flower_shop", "greenhouse"]:
		path = "res://assets/environment/interiors/floor_tile.svg"
	return load(path) as Texture2D

func _ready() -> void:
	y_sort_enabled = true
	_build_room_shell()
	_populate_furniture()
	_build_wall_colliders()

func _build_room_shell() -> void:
	# Cozy background outside room walls
	var backdrop := ColorRect.new()
	backdrop.color = Color("#243328")
	backdrop.position = Vector2(-600, -400)
	backdrop.size = room_size + Vector2(1200, 800)
	backdrop.z_index = -30
	add_child(backdrop)

	# Room wall area (top strip) — textured, tiled wainscot panel
	var wall_rect := TextureRect.new()
	wall_rect.texture = _wall_tex
	wall_rect.stretch_mode = TextureRect.STRETCH_TILE
	wall_rect.modulate = wall_color.lerp(Color.WHITE, 0.55)
	wall_rect.position = Vector2(0, 0)
	wall_rect.size = Vector2(room_size.x, 92)
	wall_rect.z_index = -20
	add_child(wall_rect)

	var wainscot := ColorRect.new()
	wainscot.color = trim_color.lightened(0.18)
	wainscot.position = Vector2(0, 92)
	wainscot.size = Vector2(room_size.x, 28)
	wainscot.z_index = -19
	add_child(wainscot)

	# Floor — real plank / stone / tile texture instead of a flat colour
	var floor_rect := TextureRect.new()
	floor_rect.texture = _floor_texture()
	floor_rect.stretch_mode = TextureRect.STRETCH_TILE
	floor_rect.modulate = floor_color.lerp(Color.WHITE, 0.62)
	floor_rect.position = Vector2(0, 120)
	floor_rect.size = Vector2(room_size.x, room_size.y - 120)
	floor_rect.z_index = -20
	add_child(floor_rect)

	# Warm contact shading where the floor meets the wall
	var floor_shadow := ColorRect.new()
	floor_shadow.color = Color(0.24, 0.17, 0.10, 0.20)
	floor_shadow.position = Vector2(0, 120)
	floor_shadow.size = Vector2(room_size.x, 18)
	floor_shadow.z_index = -18
	add_child(floor_shadow)

	# Outer wall border frame
	var border_top := ColorRect.new()
	border_top.color = trim_color.darkened(0.25)
	border_top.position = Vector2(0, 0)
	border_top.size = Vector2(room_size.x, 14)
	border_top.z_index = -15
	add_child(border_top)

	# Windows on the north wall, drawn as real window art with curtains and a
	# view outside (a raw coloured rectangle read as an empty hole).
	var window_tex: Texture2D = load("res://assets/environment/interiors/window.svg")
	var win_xs := [112.0, room_size.x - 220.0]
	for wx in win_xs:
		var win := Sprite2D.new()
		win.texture = window_tex
		win.centered = false
		win.position = Vector2(wx, 14)
		win.z_index = -16
		add_child(win)
		var sunbeam := Polygon2D.new()
		sunbeam.polygon = PackedVector2Array([
			Vector2(wx + 8, 96), Vector2(wx + 100, 96),
			Vector2(wx + 128, 196), Vector2(wx - 20, 196)
		])
		sunbeam.color = Color(1.0, 0.96, 0.78, 0.11)
		sunbeam.z_index = -17
		add_child(sunbeam)

	# Keep the exit recognizable when the player stands on the threshold.
	# Draw the door above the floor but behind the player and room props.
	var door_anchor := Node2D.new()
	door_anchor.name = "ExitDoorVisual"
	door_anchor.position = exit_position - Vector2(0, 10)
	door_anchor.z_index = -1
	add_child(door_anchor)

	var door_frame := ColorRect.new()
	door_frame.color = trim_color.darkened(0.32)
	door_frame.position = Vector2(-46, -82)
	door_frame.size = Vector2(92, 84)
	door_anchor.add_child(door_frame)

	var door_panel := ColorRect.new()
	door_panel.color = Color("#8b543b")
	door_panel.position = Vector2(-38, -74)
	door_panel.size = Vector2(76, 74)
	door_anchor.add_child(door_panel)

	var upper_panel := ColorRect.new()
	upper_panel.color = Color("#a96b49")
	upper_panel.position = Vector2(-27, -65)
	upper_panel.size = Vector2(54, 27)
	door_anchor.add_child(upper_panel)

	var lower_panel := ColorRect.new()
	lower_panel.color = Color("#a96b49")
	lower_panel.position = Vector2(-27, -32)
	lower_panel.size = Vector2(54, 22)
	door_anchor.add_child(lower_panel)

	var knob := ColorRect.new()
	knob.color = Color("#f1d27a")
	knob.position = Vector2(25, -42)
	knob.size = Vector2(7, 7)
	door_anchor.add_child(knob)

	var mat := ColorRect.new()
	mat.color = Color("#a8624d")
	mat.position = Vector2(-52, 1)
	mat.size = Vector2(104, 16)
	door_anchor.add_child(mat)

	var door_label := Label.new()
	door_label.text = "GARDEN EXIT"
	door_label.position = Vector2(-62, -126)
	door_label.custom_minimum_size = Vector2(124, 20)
	door_label.size = door_label.custom_minimum_size
	door_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	door_label.add_theme_font_size_override("font_size", 11)
	door_label.add_theme_color_override("font_color", Color("#fff7e2"))
	door_label.add_theme_color_override("font_outline_color", Color("#3b281c"))
	door_label.add_theme_constant_override("outline_size", 3)
	door_anchor.add_child(door_label)

	interactables.append({
		"kind": "exit_door",
		"id": "exit",
		"position": exit_position,
		"hint": "E · Exit to Garden"
	})

func _build_wall_colliders() -> void:
	var walls := [
		{"pos": Vector2(room_size.x * 0.5, 58), "size": Vector2(room_size.x, 116)}, # North wall
		{"pos": Vector2(room_size.x * 0.5, room_size.y + 12), "size": Vector2(room_size.x, 24)}, # South wall
		{"pos": Vector2(-12, room_size.y * 0.5), "size": Vector2(24, room_size.y)}, # West wall
		{"pos": Vector2(room_size.x + 12, room_size.y * 0.5), "size": Vector2(24, room_size.y)} # East wall
	]
	for w in walls:
		_add_blocker(w.pos, w.size)

func _add_blocker(at: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = at
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	add_child(body)

func _add_prop(tex_path: String, at: Vector2, scale_val: Vector2, collider_size: Vector2 = Vector2.ZERO, kind: String = "", id: String = "", hint: String = "", z_val: int = 0) -> Sprite2D:
	var anchor := Node2D.new()
	anchor.position = at
	anchor.z_index = z_val
	# Soft contact shadow so furniture sits on the floor instead of floating.
	if kind != "" or collider_size != Vector2.ZERO:
		var shadow := Sprite2D.new()
		shadow.texture = preload("res://assets/environment/decorations/shadow_soft.svg")
		shadow.scale = Vector2(0.62, 0.42)
		shadow.modulate = Color(1, 1, 1, 0.42)
		shadow.position = Vector2(0, 14)
		shadow.z_index = -1
		anchor.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.texture = load(tex_path)
	sprite.scale = scale_val
	anchor.add_child(sprite)
	add_child(anchor)
	if collider_size != Vector2.ZERO:
		_add_blocker(at, collider_size)
	if not kind.is_empty():
		var location_name := _location_label_name(kind, id, hint)
		var tag := _make_location_label(location_name, Vector2(-90, -52))
		tag.z_index = 15
		tag.hide()
		anchor.add_child(tag)
		interactables.append({
			"kind": kind,
			"id": id,
			"position": at,
			"hint": hint,
			"name": location_name,
			"label": tag,
			"visual": anchor
		})
	return sprite

func _add_indoor_npc(npc_id: String, tex_path: String, at: Vector2, hint: String) -> void:
	var anchor := Node2D.new()
	anchor.position = at
	var sprite := Sprite2D.new()
	sprite.texture = load(tex_path)
	sprite.position = Vector2(0, -24)
	sprite.scale = Vector2(0.58, 0.58)
	anchor.add_child(sprite)
	add_child(anchor)
	_add_blocker(at + Vector2(0, 6), Vector2(24, 18))
	var npc_name := str({"mara": "Mara · Market Vendor", "tessa": "Tessa · Flower Seller"}.get(npc_id, npc_id.capitalize()))
	var tag := _make_location_label(npc_name, Vector2(-90, -76))
	tag.z_index = 15
	tag.hide()
	anchor.add_child(tag)
	interactables.append({
		"kind": "indoor_npc",
		"id": npc_id,
		"position": at,
		"hint": hint,
		"name": npc_name,
		"label": tag,
		"visual": anchor
	})

func _make_location_label(label_text: String, at: Vector2) -> Label:
	var label := Label.new()
	label.text = label_text
	label.position = at
	label.custom_minimum_size = Vector2(180, 22)
	label.size = label.custom_minimum_size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color("#fff6de"))
	label.add_theme_color_override("font_outline_color", Color("#3b281c"))
	label.add_theme_color_override("font_shadow_color", Color(0.12, 0.09, 0.06, 0.9))
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _location_label_name(kind: String, item_id: String, hint: String) -> String:
	match kind:
		"bed": return "Farmhouse Bed"
		"wardrobe": return "Wardrobe"
		"chest": return "Storage Chest"
		"kitchen": return "Kitchen"
		"journal": return "Grandpa's Letters" if item_id == "letters" else "Grandpa's Journal"
		"photo": return "Family Photograph"
		"bookshelf": return "Flower Care Guide" if item_id == "flower_guide" else "Gardening Guide"
		"tool_rack": return "Garden Tool Rack"
		"shed_seeds": return "Grandpa's Seed Shelf"
		"fertilizer_crate": return "Compost Fertilizer"
		"market_counter": return "Village Market Shop" if item_id == "shop" else "Seeds & Produce"
		"expansion_board": return "Garden Expansion Board"
		"flower_counter": return "Flower Shop Counter"
		"potting_bench": return "Greenhouse Potting Bench"
	return hint.trim_prefix("E · ")

func _populate_furniture() -> void:
	match building_id:
		"farmhouse":
			_populate_farmhouse()
		"greenhouse":
			_populate_greenhouse()
		"shed":
			_populate_shed()
		"market":
			_populate_market()
		"flower_shop":
			_populate_flower_shop()

func _populate_farmhouse() -> void:
	# Living room (Center-Left)
	_add_prop("res://assets/environment/interiors/rug.svg", Vector2(280, 340), Vector2(1.2, 1.15), Vector2.ZERO, "", "", "", -14)
	_add_prop("res://assets/environment/interiors/fireplace.svg", Vector2(290, 145), Vector2(0.95, 0.95), Vector2(96, 46))
	_add_prop("res://assets/environment/interiors/sofa.svg", Vector2(195, 268), Vector2(0.95, 0.95), Vector2(110, 44))
	_add_prop("res://assets/environment/interiors/table_wood.svg", Vector2(295, 345), Vector2(0.95, 0.95), Vector2(78, 42))
	_add_prop("res://assets/environment/interiors/bookshelf.svg", Vector2(155, 145), Vector2(0.90, 0.90), Vector2(86, 48), "bookshelf", "guide", "E · Gardening Guide")

	# Kitchen (Bottom-Left)
	_add_prop("res://assets/environment/interiors/kitchen_counter.svg", Vector2(150, 470), Vector2(1.05, 1.05), Vector2(138, 48), "kitchen", "stove", "E · Cook Cozy Recipes")
	_add_prop("res://assets/environment/interiors/table_wood.svg", Vector2(275, 515), Vector2(0.90, 0.90), Vector2(76, 42), "kitchen", "dining", "E · Cook Cozy Recipes")

	# Memory Corner (Top-Center / East)
	_add_prop("res://assets/environment/interiors/desk_journal.svg", Vector2(485, 170), Vector2(1.0, 1.0), Vector2(96, 52), "journal", "grandpa_journal", "E · Read Grandfather's Journal")
	_add_prop("res://assets/environment/interiors/photo_frame.svg", Vector2(585, 72), Vector2(0.90, 0.90), Vector2.ZERO, "photo", "house_photo", "E · Inspect Family Photograph", -14)
	# Make wall photo reachable from below
	interactables[interactables.size() - 1]["position"] = Vector2(585, 145)
	_add_prop("res://assets/environment/interiors/bookshelf.svg", Vector2(675, 145), Vector2(0.95, 0.95), Vector2(90, 48), "journal", "letters", "E · Read Grandfather's Letters")

	# Bedroom (East Side)
	_add_prop("res://assets/environment/interiors/bed.svg", Vector2(882, 215), Vector2(0.90, 0.90), Vector2(72, 92), "bed", "farmhouse_bed", "E · Sleep until Next Day")
	_add_prop("res://assets/environment/interiors/wardrobe.svg", Vector2(855, 385), Vector2(0.95, 0.95), Vector2(72, 66), "wardrobe", "wardrobe", "E · Change Gardener Outfit")
	_add_prop("res://assets/environment/interiors/chest.svg", Vector2(730, 475), Vector2(1.0, 1.0), Vector2(66, 46), "chest", "farmhouse_chest", "E · Open Storage Chest")
	# Cozy dressing: indoor plants, flower pots, a wall lamp and a shelf of jars.
	_add_prop("res://assets/environment/interiors/indoor_plant.svg", Vector2(730, 262), Vector2(0.86, 0.86), Vector2(36, 22))
	_add_prop("res://assets/environment/interiors/flower_pot.svg", Vector2(410, 470), Vector2(0.95, 0.95), Vector2(30, 18))
	_add_prop("res://assets/environment/interiors/flower_pot.svg", Vector2(565, 200), Vector2(0.92, 0.92), Vector2(30, 18))
	_add_prop("res://assets/environment/interiors/shelf_jars.svg", Vector2(370, 150), Vector2(0.95, 0.95), Vector2(80, 26))
	_add_prop("res://assets/environment/interiors/wall_lamp.svg", Vector2(230, 74), Vector2(0.95, 0.95), Vector2.ZERO)

func _populate_greenhouse() -> void:
	_add_prop("res://assets/environment/interiors/potting_bench.svg", Vector2(215, 165), Vector2(1.05, 1.05), Vector2(118, 48), "potting_bench", "bench", "E · Greenhouse Potting Bench")
	_add_prop("res://assets/environment/interiors/flower_display.svg" if ResourceLoader.exists("res://assets/environment/interiors/flower_display.svg") else "res://assets/environment/decorations/bush_flowering.svg", Vector2(105, 420), Vector2(0.95, 0.95), Vector2(60, 40))
	_add_prop("res://assets/environment/decorations/bush_flowering.svg", Vector2(735, 420), Vector2(0.95, 0.95), Vector2(60, 40))

	# 4 Indoor Greenhouse Plots
	var plot_scene: PackedScene = preload("res://scenes/garden/garden_plot.tscn")
	var gh_positions := [
		Vector2(240, 310), Vector2(600, 310),
		Vector2(240, 420), Vector2(600, 420)
	]
	for i in range(gh_positions.size()):
		var plot := plot_scene.instantiate() as Node2D
		plot.position = gh_positions[i]
		plot.set("plot_index", i)
		plot.set("is_greenhouse", true)
		# Greenhouse beds continue the numbering after the outdoor beds so every
		# bed in the game has its own permanent "Garden Bed N" label.
		plot.set("bed_number", GameState.BASE_PLOT_COUNT + i + 1)
		add_child(plot)
		indoor_plots.append(plot)
		interactables.append({
			"kind": "gh_plot",
			"id": str(i),
			"index": i,
			"position": gh_positions[i],
			"hint": "E · Tend Greenhouse Bed",
			"name": "Garden Bed %d" % (GameState.BASE_PLOT_COUNT + i + 1)
		})

func _populate_shed() -> void:
	_add_prop("res://assets/environment/interiors/tool_rack.svg", Vector2(180, 150), Vector2(1.05, 1.05), Vector2(84, 44), "tool_rack", "tools", "E · Inspect Gardening Tools")
	_add_prop("res://assets/environment/interiors/bookshelf.svg", Vector2(360, 150), Vector2(0.95, 0.95), Vector2(90, 46), "shed_seeds", "seed_shelf", "E · Check Grandpa's Seed Shelf")
	_add_prop("res://assets/environment/interiors/chest.svg", Vector2(165, 340), Vector2(1.0, 1.0), Vector2(66, 46), "chest", "shed_chest", "E · Open Storage Chest")
	_add_prop("res://assets/environment/interiors/potting_bench.svg", Vector2(545, 340), Vector2(1.0, 1.0), Vector2(114, 46), "fertilizer_crate", "fertilizer", "E · Buy Compost Fertilizer (%d coins)" % int(GameState.SHOP_ITEMS["fertilizer"].cost))

func _populate_market() -> void:
	_add_prop("res://assets/environment/interiors/rug.svg", Vector2(420, 345), Vector2(1.15, 0.95), Vector2.ZERO, "", "", "", -14)
	_add_prop("res://assets/environment/interiors/shop_counter.svg", Vector2(420, 210), Vector2(1.15, 1.15), Vector2(152, 48), "market_counter", "shop", "E · Open Market Shop (Buy & Sell)")
	_add_indoor_npc("mara", "res://assets/characters/villagers/mara.svg", Vector2(420, 160), "E · Talk to Mara")
	_add_prop("res://assets/environment/interiors/bookshelf.svg", Vector2(145, 165), Vector2(0.95, 0.95), Vector2(90, 46), "expansion_board", "expand", "E · Garden Expansion Board")
	_add_prop("res://assets/environment/interiors/potting_bench.svg", Vector2(695, 175), Vector2(1.0, 1.0), Vector2(112, 46), "market_counter", "produce", "E · Sell Crops to Bram")
	_add_indoor_npc("bram", "res://assets/characters/villagers/farmer_eli.svg", Vector2(695, 125), "E · Sell Harvest to Bram")

func _populate_flower_shop() -> void:
	_add_prop("res://assets/environment/interiors/rug.svg", Vector2(390, 345), Vector2(1.1, 0.95), Vector2.ZERO, "", "", "", -14)
	_add_prop("res://assets/environment/interiors/shop_counter.svg", Vector2(390, 205), Vector2(1.1, 1.1), Vector2(146, 48), "flower_counter", "flower_shop", "E · Buy Flowers & Lanterns")
	_add_indoor_npc("tessa", "res://assets/characters/villagers/tessa_flower_seller.svg", Vector2(390, 155), "E · Talk to Tessa")
	_add_prop("res://assets/environment/decorations/bush_flowering.svg", Vector2(130, 185), Vector2(1.0, 1.0), Vector2(64, 42))
	_add_prop("res://assets/environment/decorations/bush_flowering.svg", Vector2(650, 185), Vector2(1.0, 1.0), Vector2(64, 42))
	_add_prop("res://assets/environment/interiors/bookshelf.svg", Vector2(135, 355), Vector2(0.90, 0.90), Vector2(88, 44), "bookshelf", "flower_guide", "E · Read Flower Care Guide")

func get_nearest_interactable(player_pos: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_dist := 92.0
	for item in interactables:
		var dist := player_pos.distance_to(item.position)
		if dist < best_dist:
			best_dist = dist
			best = item
	return best
