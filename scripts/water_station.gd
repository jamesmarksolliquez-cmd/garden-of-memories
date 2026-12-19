extends Node2D
class_name WaterStation

@export var current_water: int = 0 : set = set_current_water
@export var max_water: int = 50 : set = set_max_water
@export var station_title: String = "Water Station" : set = set_station_title

# Wood colors matched exactly from soil_plot.svg (garden bed timber frame)
# Dry bed frame: fill="#b4804d" stroke="#5f4029" stroke-width="3.4"
# Watered bed frame: fill="#a27041" stroke="#523723"
# Top lip highlight: "#dcb079" opacity="0.9"
# Horizontal ridges (lit crests): "#c08f5c" stroke-width="6" opacity="0.95"
# Horizontal furrows (shadow grooves): "#3a2413" stroke-width="4.4" opacity="0.9"
# Groove lip highlights: "#d8ab77" stroke-width="1.5" opacity="0.7"
# Inner recess shadow: "#2b1a0c" opacity="0.45"
# Corner bolts: "#efd6a6" fill, "#5f4029" stroke-width="1"
const OUTLINE_BARREL := Color("#5f4029")
const OUTLINE_SIGN := Color("#5f4029")
const OUTLINE_BAND := Color("#4f3524")
const WOOD_BARREL := Color("#b4804d")
const WOOD_RIM := Color("#dcb079")
const WOOD_POST := Color("#b4804d")
const WOOD_SEAM := Color("#5f4029")
const WOOD_HIGHLIGHT := Color("#efd6a6")
const WOOD_CAVITY := Color("#523723")
const IRON_BAND := Color("#7e8188")
const WATER_FILL := Color("#6ccade")
const WATER_STROKE := Color("#377787")
const WATER_SHINE := Color("#e2fbff")
## Text treatment shared with BedLabel so the world labels match.
const SIGN_TEXT := Color("#fff6de")
const SIGN_OUTLINE := Color("#3b281c")
const SIGN_OUTLINE_SIZE := 4
const GROUND_SHADOW := Color(0.173, 0.259, 0.173, 0.22)

# Garden bed wood detail colors
const PLANK_RIDGE := Color("#c08f5c")
const PLANK_FURROW := Color("#3a2413")
const PLANK_LIP := Color("#d8ab77")
const INNER_RECESS := Color("#2b1a0c")
const BOLT_FILL := Color("#efd6a6")

# Enhanced water colors for realism
const WATER_DEEP := Color("#4aa8c8")
const WATER_SURFACE := Color("#8de8ff")
const WATER_CAUSTIC := Color("#a0f0ff")
const WATER_EDGE_DARK := Color("#2d6b7a")
const WATER_REFLECTION := Color("#b8efff", 0.6)

## Generated wooden hanging sign-board art (blank chalkboard; the live title
## and water level are drawn on top as the two Label lines below).
const BOARD_TEX: Texture2D = preload("res://assets/environment/decorations/water_station_board.png")
## Board display size in world pixels (the PNG is 1045x708; both axes use the
## same factor so the artwork keeps its exact proportions).
const BOARD_SIZE := Vector2(104.0, 70.5)
## Where the inset dark chalkboard panel starts inside the board (fractions of
## BOARD_SIZE), so the text sits centered on the chalk, not on the wood frame.
const BOARD_PANEL_LEFT := 0.10
const BOARD_PANEL_RIGHT := 0.90
const BOARD_PANEL_TOP := 0.235
const BOARD_PANEL_BOTTOM := 0.865

## World label pieces: each line is its own centered Label, using the same
## sizes / outline / shadow / gap as BedLabel so all world text is uniform.
var board_sprite: Sprite2D
var title_label: Label
var level_label: Label
const LABEL_GAP := 2.0
const LABEL_TITLE_FONT_SIZE := 15
const LABEL_LEVEL_FONT_SIZE := 12
const LABEL_TITLE_HEIGHT := 17.0
const LABEL_LEVEL_HEIGHT := 15.0
const LABEL_WIDTH := 196.0
## Distance from the station origin down to the bottom of the level line.
## The board's lower edge hangs just above the barrel rim (rim top is y=-46).
const LABEL_ANCHOR_Y := -49.0

# Animation time for water shimmer
var _anim_time: float = 0.0

func _ready() -> void:
	# Generated wooden hanging board behind the station text.
	board_sprite = Sprite2D.new()
	board_sprite.name = "BoardSprite"
	board_sprite.texture = BOARD_TEX
	board_sprite.centered = false
	var tex_size := BOARD_TEX.get_size()
	board_sprite.scale = Vector2(BOARD_SIZE.x / tex_size.x, BOARD_SIZE.y / tex_size.y)
	board_sprite.position = Vector2(-BOARD_SIZE.x * 0.5, LABEL_ANCHOR_Y - BOARD_SIZE.y)
	add_child(board_sprite)
	# Two world-text lines (title + level) centered on the board's chalk panel.
	title_label = _make_label("StationTitle", LABEL_TITLE_FONT_SIZE, LABEL_TITLE_HEIGHT)
	level_label = _make_label("StationLevel", LABEL_LEVEL_FONT_SIZE, LABEL_LEVEL_HEIGHT)
	var panel_top := board_sprite.position.y + BOARD_SIZE.y * BOARD_PANEL_TOP
	var panel_bottom := board_sprite.position.y + BOARD_SIZE.y * BOARD_PANEL_BOTTOM
	var panel_center_y := (panel_top + panel_bottom) * 0.5
	var block_height := LABEL_TITLE_HEIGHT + LABEL_GAP + LABEL_LEVEL_HEIGHT
	var title_y := panel_center_y - block_height * 0.5
	var level_y := title_y + LABEL_TITLE_HEIGHT + LABEL_GAP
	title_label.position = Vector2(-LABEL_WIDTH * 0.5, title_y)
	level_label.position = Vector2(-LABEL_WIDTH * 0.5, level_y)
	add_child(title_label)
	add_child(level_label)
	_refresh_all()

func set_current_water(value: int) -> void:
	current_water = clampi(value, 0, max_water)
	_refresh_all()

func set_max_water(value: int) -> void:
	max_water = max(1, value)
	current_water = clampi(current_water, 0, max_water)
	_refresh_all()

func set_station_title(value: String) -> void:
	station_title = value
	_refresh_all()

## 0.0 (empty) .. 1.0 (full). The top water ellipse is drawn from this ratio
## and disappears entirely at 0, so QA can assert on the station itself.
func get_water_ratio() -> float:
	return clampf(float(current_water) / float(max(1, max_water)), 0.0, 1.0)

## Builds one centered line with the exact text treatment of BedLabel
## (same cream fill, dark outline, shadow, alignment and box sizing).
func _make_label(node_name: String, font_size: int, line_height: float) -> Label:
	var label := Label.new()
	label.name = node_name
	label.custom_minimum_size = Vector2(LABEL_WIDTH, line_height)
	label.size = Vector2(LABEL_WIDTH, line_height)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.clip_text = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", SIGN_TEXT)
	label.add_theme_color_override("font_outline_color", SIGN_OUTLINE)
	label.add_theme_constant_override("outline_size", SIGN_OUTLINE_SIZE)
	label.add_theme_color_override("font_shadow_color", Color(0.12, 0.09, 0.06, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	# Absolute z (not relative to the y-sorted world) so nothing can cover it.
	label.z_as_relative = false
	label.z_index = 120
	return label

func _refresh_all() -> void:
	if title_label != null:
		title_label.text = station_title
	if level_label != null:
		level_label.text = "%d / %d" % [current_water, max_water]
	queue_redraw()

func _process(delta: float) -> void:
	_anim_time += delta * 2.0  # Slow gentle animation
	queue_redraw()

# Everything is drawn with filled shapes at integer coordinates and the node
# itself stays at scale 1.0. Thin antialiased strokes under a moving camera
# crawl/shimmer (the old design visibly wobbled while walking); filled
# polygons rasterise like the project's SVG sprites and stay put.
func _draw() -> void:
	var ratio := get_water_ratio()

	# 1. Soft ground shadow, same treatment as the other garden props.
	draw_ellipse(Vector2(0, 32), 38.0, 6.0, GROUND_SHADOW, true)



	# 3. Tapered wooden barrel: filled outline polygon, then inset fill.
	var barrel_outline := PackedVector2Array([
		Vector2(-33, -36), Vector2(33, -36), Vector2(38, -18), Vector2(39, 2),
		Vector2(34, 18), Vector2(26, 27), Vector2(12, 30), Vector2(-12, 30),
		Vector2(-26, 27), Vector2(-34, 18), Vector2(-39, 2), Vector2(-38, -18)
	])
	draw_colored_polygon(barrel_outline, OUTLINE_BARREL)
	var barrel_fill := PackedVector2Array([
		Vector2(-30, -33), Vector2(30, -33), Vector2(35, -18), Vector2(36, 2),
		Vector2(31, 17), Vector2(24, 24), Vector2(11, 27), Vector2(-11, 27),
		Vector2(-24, 24), Vector2(-31, 17), Vector2(-36, 2), Vector2(-35, -18)
	])
	draw_colored_polygon(barrel_fill, WOOD_BARREL)

	# 4. Horizontal planks wrapped around barrel curve (matching garden bed horizontal ridges/furrows)
	var plank_y_positions := [-25, -9, 7, 23]
	for py in plank_y_positions:
		var width_at_y := _barrel_width_at_y(py)
		var half_w := width_at_y / 2.0
		var left_x := -half_w
		var right_x := half_w
		
		# Ridge (lit crest) - top edge of plank
		draw_line(Vector2(left_x, py), Vector2(right_x, py), PLANK_RIDGE, 3)
		# Furrow (shadow groove) - bottom edge of plank
		draw_line(Vector2(left_x, py + 8), Vector2(right_x, py + 8), PLANK_FURROW, 2)
		# Groove lip highlight
		draw_line(Vector2(left_x, py + 4), Vector2(right_x, py + 4), PLANK_LIP, 1)

	# 5. Inner recess shadow at top of barrel
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28, -30), Vector2(28, -30), Vector2(26, -22), Vector2(-26, -22)
	]), INNER_RECESS)

	# 6. Warm highlight strip down the left staves
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -29), Vector2(-22, -29), Vector2(-24, 17), Vector2(-29, 17)
	]), WOOD_HIGHLIGHT)

	# 7. Subtle vertical wood grain lines
	for grain_x in [-20.0, -10.0, 0.0, 10.0, 20.0]:
		draw_line(Vector2(grain_x, -30), Vector2(grain_x, 24), WOOD_SEAM, 1)

	# 8. Iron hoops: dark outline band with the grey band inset inside it.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-37, -15), Vector2(37, -15), Vector2(38, -7), Vector2(-38, -7)
	]), OUTLINE_BAND)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-36, -13), Vector2(36, -13), Vector2(37, -9), Vector2(-37, -9)
	]), IRON_BAND)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-35, 10), Vector2(35, 10), Vector2(33, 19), Vector2(-33, 19)
	]), OUTLINE_BAND)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34, 12), Vector2(34, 12), Vector2(32, 17), Vector2(-32, 17)
	]), IRON_BAND)

	# 9. Rim, dark cavity, and the realistic water surface
	draw_ellipse(Vector2(0, -36), 36.0, 10.0, OUTLINE_BARREL, true)
	draw_ellipse(Vector2(0, -36), 33.0, 8.0, WOOD_RIM, true)
	draw_ellipse(Vector2(0, -36), 27.0, 6.0, WOOD_CAVITY, true)
	
	if ratio > 0.0:
		_draw_realistic_water(ratio)

	# 10. Water level indicator marks on barrel side (visual feedback)
	_draw_water_level_marks()

func _draw_realistic_water(ratio: float) -> void:
	# Water ellipse dimensions based on ratio
	var water_rx := clampi(roundi(lerpf(10.0, 26.0, ratio)), 10, 26)
	var water_ry := clampi(roundi(lerpf(2.0, 6.0, ratio)), 2, 6)
	var water_center := Vector2(0, -36)
	
	# Base water body - deep color
	draw_ellipse(water_center, float(water_rx), float(water_ry), WATER_DEEP, true)
	
	# Water surface highlight (lighter top layer)
	var surface_ry := maxi(1, water_ry / 2)
	draw_ellipse(water_center + Vector2(0, -water_ry * 0.3), float(water_rx * 0.9), float(surface_ry), WATER_SURFACE, true)
	
	# Animated caustic shimmer lines on water surface
	var shimmer_count := maxi(2, water_rx / 8)
	for i in range(shimmer_count):
		var offset_x := sin(_anim_time + i * 2.5) * (water_rx * 0.3)
		var shimmer_y := water_center.y - water_ry * 0.4 + i * 1.5
		var shimmer_alpha := 0.3 + 0.2 * sin(_anim_time * 1.5 + i)
		var shimmer_color := Color(WATER_CAUSTIC.r, WATER_CAUSTIC.g, WATER_CAUSTIC.b, shimmer_alpha)
		draw_line(
			Vector2(-water_rx * 0.4 + offset_x, shimmer_y),
			Vector2(water_rx * 0.4 + offset_x, shimmer_y),
			shimmer_color,
			1
		)
	
	# Water edge dark ring (depth perception)
	draw_ellipse(water_center, float(water_rx + 1), float(water_ry + 1), WATER_EDGE_DARK, false)
	draw_ellipse(water_center, float(water_rx), float(water_ry), WATER_STROKE, false)
	
	# Main reflection highlight (top-left)
	var shine_rx := maxi(3, water_rx / 3)
	var shine_ry := maxi(1, water_ry / 3)
	draw_ellipse(Vector2(-water_rx / 3, -37 - water_ry * 0.1), float(shine_rx), float(shine_ry), WATER_SHINE, true)
	
	# Secondary subtle reflection
	if water_rx > 15:
		draw_ellipse(Vector2(water_rx / 4, -36), float(shine_rx * 0.5), float(shine_ry * 0.5), WATER_REFLECTION, true)
	
	# Water fill level side indicator (transparent overlay showing volume)
	var fill_height := lerpf(0.0, 55.0, ratio)  # From bottom of barrel (-33+60=27) to top
	# Draw subtle vertical fill line on barrel interior
	var fill_y := 27.0 - fill_height
	if fill_y < 27.0:
		var width_at_fill := _barrel_width_at_y(fill_y)
		var half_fill_w := width_at_fill * 0.4
		draw_line(
			Vector2(-half_fill_w, fill_y),
			Vector2(half_fill_w, fill_y),
			Color(WATER_SURFACE.r, WATER_SURFACE.g, WATER_SURFACE.b, 0.4),
			2
		)

func _draw_water_level_marks() -> void:
	# Draw subtle water level marks on the barrel exterior (25%, 50%, 75%)
	var mark_positions := [0.25, 0.5, 0.75]
	for pct in mark_positions:
		var y := lerpf(27.0, -33.0, pct)  # From bottom to top of barrel interior
		var width_at_y := _barrel_width_at_y(y)
		var mark_x := width_at_y / 2.0 + 5  # Just outside barrel
		
		# Small notch mark
		draw_line(
			Vector2(mark_x, y),
			Vector2(mark_x + 6, y),
			Color(WOOD_SEAM.r, WOOD_SEAM.g, WOOD_SEAM.b, 0.4),
			2
		)
		draw_line(
			Vector2(-mark_x, y),
			Vector2(-mark_x - 6, y),
			Color(WOOD_SEAM.r, WOOD_SEAM.g, WOOD_SEAM.b, 0.4),
			2
		)
		
		# Percentage label (tiny) - only show if water is near this level
		var ratio := get_water_ratio()
		if abs(ratio - pct) < 0.15:
			# Small indicator dot
			draw_circle(Vector2(mark_x + 10, y), 3, WATER_FILL)
			draw_circle(Vector2(-mark_x - 10, y), 3, WATER_FILL)

func _barrel_width_at_y(y: float) -> float:
	var t := (y + 33.0) / 60.0
	if t <= 0.25:
		return lerpf(60.0, 70.0, t / 0.25)
	elif t <= 0.58:
		return lerpf(70.0, 72.0, (t - 0.25) / 0.33)
	elif t <= 0.83:
		return lerpf(72.0, 62.0, (t - 0.58) / 0.25)
	else:
		return lerpf(62.0, 22.0, (t - 0.83) / 0.17)
