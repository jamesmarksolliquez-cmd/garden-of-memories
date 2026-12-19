extends Node
## Renders an asset catalogue sheet (seeds, produce, crop stages, trees,
## buildings, water, interiors) into documentation/art_sheet/ for visual QA.

const OUT_DIR := "res://documentation/art_sheet/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	await _shoot_list("seeds", "res://assets/crops/seeds")
	await _shoot_list("produce", "res://assets/crops", true)
	await _shoot_list("stages", "res://assets/crops/stages")
	await _shoot_list("trees", "res://assets/environment/trees")
	await _shoot_list("buildings", "res://assets/environment/buildings")
	await _shoot_list("interiors", "res://assets/environment/interiors")
	await _shoot_list("grass", "res://assets/environment/grass")
	await _shoot_list("props", "res://assets/environment/decorations")
	get_tree().quit(0)

func _shoot_list(tag: String, dir_path: String, recursive: bool = false) -> void:
	var files: Array[String] = []
	_collect(dir_path, files, recursive)
	files.sort()
	var card_size := Vector2(150, 150)
	var cols := 6
	var rows := int(ceil(float(files.size()) / float(cols)))
	var plate := ColorRect.new()
	plate.color = Color("#5b7a52")
	plate.position = Vector2.ZERO
	plate.size = Vector2(cols * card_size.x, max(rows, 1) * card_size.y + 40)
	add_child(plate)
	var title := Label.new()
	title.text = tag
	title.position = Vector2(10, 6)
	title.add_theme_color_override("font_color", Color.WHITE)
	plate.add_child(title)
	for i in range(files.size()):
		var path := files[i]
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var spr := Sprite2D.new()
		spr.texture = tex
		var longest := maxf(float(tex.get_width()), float(tex.get_height()))
		var s := clampf(116.0 / maxf(longest, 1.0), 0.12, 2.4)
		spr.scale = Vector2(s, s)
		spr.position = plate.position + Vector2((i % cols) * card_size.x + card_size.x * 0.5, (i / cols) * card_size.y + card_size.y * 0.5 + 20)
		add_child(spr)
		var cap := Label.new()
		cap.text = path.get_file().get_basename()
		cap.position = spr.position + Vector2(-70, 54)
		cap.custom_minimum_size = Vector2(140, 16)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.add_theme_font_size_override("font_size", 11)
		cap.add_theme_color_override("font_color", Color("#fdf6e3"))
		cap.add_theme_constant_override("outline_size", 3)
		cap.add_theme_color_override("font_outline_color", Color("#21301f"))
		add_child(cap)
	await _wait_frames(3)
	await _snap("sheet_" + tag + ".png")
	plate.queue_free()
	for child in get_children():
		if child is Sprite2D or (child is Label and child != plate):
			child.queue_free()
	await _wait_frames(2)

func _collect(dir_path: String, out: Array[String], recursive: bool) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var f := dir.get_next()
	while f != "":
		if f.begins_with("."):
			f = dir.get_next()
			continue
		var full := dir_path.path_join(f)
		if dir.current_is_dir():
			if recursive:
				_collect(full, out, recursive)
		elif f.ends_with(".svg") or f.ends_with(".png"):
			out.append(full)
		f = dir.get_next()
	dir.list_dir_end()

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT_DIR + filename)
	print("sheet saved: " + filename)
