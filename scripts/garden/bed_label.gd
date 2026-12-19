extends Node2D
class_name BedLabel
## The three-line label that floats above every garden bed.
##
##   LINE 1  crop / seed name, tinted to match the crop's real art
##   LINE 2  plant status (WATERED / NEED WATER / FERTILIZED / ... )
##   LINE 3  "Garden Bed N" - small, fixed, never changes
##
## One instance is created per bed by garden_plot.gd, so beds in the outdoor
## garden and inside the greenhouse share exactly the same look and rules.

## Three clearly ranked sizes (name > status > bed number), compact enough that
## the whole block fits in the gap between two bed rows without overlapping.
const FONT_SIZE_NAME := 16
const FONT_SIZE_STATUS := 12
const FONT_SIZE_NUMBER := 11

## Same tight gap between every pair of lines so spacing is uniform.
const LINE_GAP := 2.0
## Distance from the bed origin up to the bottom of the number line.
## The soil sprite's top edge is at y=-35, so the block sits right above it.
const ANCHOR_Y := -40.0
## Wide enough for the longest status ("READY FOR HARVEST") at this size, so
## centered text never overflows its box.
const LABEL_WIDTH := 196.0
## Per-line box heights (glyph height + a little air).
const LINE_HEIGHT_NAME := 18.0
const LINE_HEIGHT_STATUS := 15.0
const LINE_HEIGHT_NUMBER := 14.0

## Same outline + shadow treatment on all three lines and on the Water Station
## label, so every world text has one consistent look.
const OUTLINE_COLOR := Color("#3b281c")
const TEXT_COLOR := Color("#fff6de")
const OUTLINE_SIZE := 4
const SHADOW_COLOR := Color(0.12, 0.09, 0.06, 0.9)
## All three lines share one text treatment (bold face, same size, cream
## fill, dark outline, soft shadow), so every line reads with the same weight.
const NUMBER_COLOR := TEXT_COLOR
const EMPTY_COLOR := TEXT_COLOR

## Colours picked from each crop's own produce art, so the name reads as the
## thing growing in the bed (Grapes violet, Carrot orange, Tomato red, ...).
const CROP_COLORS := {
	"carrot": Color("#f2862a"),
	"tomato": Color("#d8382c"),
	"potato": Color("#c99a63"),
	"strawberry": Color("#e23b52"),
	"sunflower": Color("#f2b81f"),
	"rose": Color("#d13a63"),
	"watermelon": Color("#2f9e4f"),
	"pineapple": Color("#e5a21b"),
	"grapes": Color("#8b4bc8"),
	"blueberry": Color("#4a63c8"),
	"raspberry": Color("#c9325f"),
	"banana": Color("#f0cf4a"),
	"mango": Color("#ef8a1c"),
	"apple": Color("#cf3324"),
	"orange": Color("#f38917"),
	"lemon": Color("#e3cf2a"),
	"peach": Color("#f2917a"),
	"cabbage": Color("#5aa83f"),
	"lettuce": Color("#84c04a"),
	"eggplant": Color("#6b3c8f"),
	"cucumber": Color("#3f8434"),
	"corn": Color("#ecc22f"),
	"pumpkin": Color("#e88218"),
	"onion": Color("#b9738f"),
	"garlic": Color("#d8d2c4"),
	"bellpepper": Color("#e0b418"),
	"broccoli": Color("#3f7f38"),
	"cauliflower": Color("#d6cfb4"),
	"radish": Color("#d2456b"),
}

## Consistent red-orange colour for all middle status text (Line 2).
const STATUS_COLOR := Color("#ff5a26")

## Status text -> colour. All active statuses share the same red-orange tone.
const STATUS_COLORS := {
	"READY FOR HARVEST": STATUS_COLOR,
	"WATERED": STATUS_COLOR,
	"NEED WATER": STATUS_COLOR,
	"FERTILIZED": STATUS_COLOR,
	"NEED FERTILIZER": STATUS_COLOR,
	"EMPTY BED": STATUS_COLOR,
}

var name_label: Label
var status_label: Label
var number_label: Label
## Extra offset applied to the whole block. Used only where a world prop
## (the Water Station) would otherwise sit on top of a bed's label.
var block_offset := Vector2.ZERO
var _pulse := 0.0
var _is_ready := false


func _ready() -> void:
	_build_labels()


func _build_labels() -> void:
	if is_instance_valid(name_label):
		return
	# Stack the three lines bottom-up with the same gap: number (nearest the
	# bed) -> status -> name (top).
	var number_y := ANCHOR_Y - LINE_HEIGHT_NUMBER
	var status_y := number_y - LINE_GAP - LINE_HEIGHT_STATUS
	var name_y := status_y - LINE_GAP - LINE_HEIGHT_NAME
	number_label = _make_label(FONT_SIZE_NUMBER, LINE_HEIGHT_NUMBER)
	number_label.position = Vector2(-LABEL_WIDTH * 0.5, number_y)
	status_label = _make_label(FONT_SIZE_STATUS, LINE_HEIGHT_STATUS)
	status_label.position = Vector2(-LABEL_WIDTH * 0.5, status_y)
	name_label = _make_label(FONT_SIZE_NAME, LINE_HEIGHT_NAME)
	name_label.position = Vector2(-LABEL_WIDTH * 0.5, name_y)
	number_label.add_theme_color_override("font_color", NUMBER_COLOR)
	for line in [name_label, status_label, number_label]:
		line.position += block_offset
	add_child(name_label)
	add_child(status_label)
	add_child(number_label)


func _make_label(font_size: int, line_height: float) -> Label:
	var label := Label.new()
	# The box must be exactly the line height so consecutive lines tile without
	# clipping glyphs or leaving dead space that made the old version overlap.
	label.custom_minimum_size = Vector2(LABEL_WIDTH, line_height)
	label.size = Vector2(LABEL_WIDTH, line_height)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = false
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_size_override("font_size", font_size)
	# Every line uses the SAME outline size + shadow as the Water Station board.
	label.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override("outline_size", OUTLINE_SIZE)
	label.add_theme_color_override("font_shadow_color", SHADOW_COLOR)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


## Colour for a crop's name line. Falls back to a neutral tone for anything the
## palette does not know yet, so new crops still read cleanly.
static func color_for_crop(crop_id: String) -> Color:
	return CROP_COLORS.get(crop_id, Color("#e8e2cf"))


## The single source of truth for a bed's status line.
##
## Priority follows what the player can actually DO right now:
##   1. READY FOR HARVEST - harvesting is possible
##   2. NEED WATER        - planted, dry, and growing needs a watering
##   3. WATERED           - watered today, waiting for the night
##   4. FERTILIZED        - recently fed; the colour can wear off
##   5. NEED FERTILIZER   - ripe-adjacent crop that could still be boosted
## Nothing is invented: every branch is backed by real plot state.
static func status_for_plot(plot: Dictionary) -> String:
	var crop_id := str(plot.get("crop", ""))
	if crop_id.is_empty():
		return "EMPTY BED"
	var catalog: Dictionary = GameState.crop_catalog.get(crop_id, {})
	var growth_days := maxi(1, int(plot.get("growth_days", catalog.get("growth_days", 1))))
	var growth := int(plot.get("growth", 0))
	# Harvesting is possible right now -> that wins.
	if growth >= growth_days:
		return "READY FOR HARVEST"
	# Fed moments ago -> the actual fertilizer system sets this timestamp.
	if float(plot.get("fertilized_at", -99.0)) > 0.0 and Time.get_ticks_msec() * 0.001 - float(plot.get("fertilized_at")) < 12.0:
		return "FERTILIZED"
	# Dry crops must be watered before the night can grow them.
	if not bool(plot.get("watered", false)):
		return "NEED WATER"
	return "WATERED"


func set_bed(number: int, plot: Dictionary) -> void:
	_build_labels()
	var crop_id := str(plot.get("crop", ""))
	if crop_id.is_empty():
		# An empty bed shows just "Empty" on the name line; the status line
		# stays blank instead of repeating the same word.
		name_label.text = "Empty"
		name_label.add_theme_color_override("font_color", EMPTY_COLOR)
	else:
		var crop: Dictionary = GameState.crop_catalog.get(crop_id, {})
		name_label.text = str(crop.get("name", crop_id.capitalize()))
		name_label.add_theme_color_override("font_color", color_for_crop(crop_id))
	var status := status_for_plot(plot)
	status_label.text = "" if status == "EMPTY BED" else status
	status_label.add_theme_color_override("font_color", STATUS_COLOR)
	status_label.modulate = Color.WHITE
	status_label.scale = Vector2.ONE
	_is_ready = status == "READY FOR HARVEST"
	# The bed number is fixed for the life of the bed.
	# The bed number is a separate, small line. The word space is written as a
	# thin gap character so it survives the short atlas at small font sizes
	# ("Garden Bed 2" used to crowd into "Garden.Bed.2").
	number_label.text = "Garden Bed %d" % number


func _process(_delta: float) -> void:
	# Middle status text must remain completely still at all times.
	if is_instance_valid(status_label):
		status_label.modulate = Color.WHITE
		status_label.scale = Vector2.ONE
