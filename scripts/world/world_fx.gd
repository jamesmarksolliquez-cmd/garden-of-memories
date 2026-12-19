extends Node2D
## Presentation layer for the outdoor world.
##
## Owns purely visual, non-gameplay decoration: the flowing water surface
## (scrolling highlights, drifting ripples, shoreline foam), ambient grass
## sway and prop shadow decals. Gameplay state is never read or written here,
## so the node can be skipped entirely without breaking any system.

const RIPPLE_TEX: Texture2D = preload("res://assets/environment/water/creek_ripples.svg")
const SHADOW_TEX: Texture2D = preload("res://assets/environment/decorations/shadow_soft.svg")

const CREEK_TOP := 0.0
const CREEK_HEIGHT := 250.0

var creek_origin := Vector2.ZERO
var creek_size := Vector2(1920, 250)

var _surface_a: Sprite2D
var _surface_b: Sprite2D
var _foam: Sprite2D
var _clock := 0.0
var _sway_items: Array[Dictionary] = []


func _ready() -> void:
	z_index = -16
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	# Water layers are only created when a creek frame is set, so a world
	# without a creek never draws (or pays for) an animated water surface.


func _build_water_layers() -> void:
	if is_instance_valid(_surface_a):
		return
	_surface_a = _make_layer(RIPPLE_TEX, 0.42, Vector2(1.0, 1.0))
	_surface_b = _make_layer(RIPPLE_TEX, 0.26, Vector2(1.28, 1.0))
	_foam = _make_layer(RIPPLE_TEX, 0.16, Vector2(0.72, 1.0))
	if is_instance_valid(_foam):
		_foam.modulate = Color(1.0, 1.0, 1.0, 0.5)
		_foam.position.y += 26.0


func _make_layer(tex: Texture2D, alpha: float, scale_v: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = scale_v
	s.position = creek_origin
	s.modulate = Color(1, 1, 1, alpha)
	add_child(s)
	return s


func set_creek_frame(origin: Vector2, size: Vector2) -> void:
	_build_water_layers()
	creek_origin = origin
	creek_size = size
	for layer in [_surface_a, _surface_b, _foam]:
		if is_instance_valid(layer):
			layer.position = origin


## Register a node whose sprite should gently sway (grass, flowers, reeds).
func add_sway(node: Node2D, amount: float = 0.02, speed: float = 1.1, phase: float = -1.0) -> void:
	if not is_instance_valid(node):
		return
	_sway_items.append({
		"node": node,
		"amount": amount,
		"speed": speed,
		"phase": phase if phase >= 0.0 else randf() * TAU,
		"base_rot": node.rotation
	})


## Drop a soft contact shadow under a world object.
func add_contact_shadow(parent: Node2D, offset: Vector2, size: Vector2, alpha: float = 0.55) -> Sprite2D:
	if not is_instance_valid(parent):
		return null
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW_TEX
	shadow.centered = true
	shadow.position = offset
	shadow.scale = Vector2(size.x / 128.0, size.y / 64.0)
	shadow.modulate = Color(1, 1, 1, alpha)
	shadow.z_index = -1
	parent.add_child(shadow)
	parent.move_child(shadow, 0)
	return shadow


func _process(delta: float) -> void:
	_clock += delta
	var w := creek_size.x
	for layer in [
		[_surface_a, 26.0, 0.0],
		[_surface_b, 44.0, 640.0],
		[_foam, 15.0, 1180.0],
	]:
		var spr: Sprite2D = layer[0]
		if is_instance_valid(spr):
			var speed: float = layer[1]
			var start: float = layer[2]
			var scroll: float = fmod(_clock * speed + start, w)
			spr.position.x = creek_origin.x - scroll
			spr.position.y = creek_origin.y + sin(_clock * 0.7 + start) * 2.4

	for item in _sway_items:
		var node: Node2D = item.node
		if not is_instance_valid(node):
			continue
		var t: float = _clock * float(item.speed) + float(item.phase)
		node.rotation = float(item.base_rot) + sin(t) * float(item.amount) + sin(t * 2.3) * float(item.amount) * 0.35
