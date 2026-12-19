extends Node2D
class_name CreekEnvironment

## Riverside entrance dressing: dirt pathway, wooden river stairs and the
## water-collection landing on the x=960 river route. Drawn once in flat,
## filled shapes at world coordinates (integer positions, unit scale) to
## match the existing SVG art and avoid any per-frame redraw/crawl.
## Static: no _process, no animation, no collision of its own — the fence
## blockers and the creek blocker live in garden_game.gd.

const DIRT_LIGHT := Color(0.910, 0.847, 0.706)  # #e8d8b4 painted path
const DIRT_MID := Color(0.827, 0.733, 0.565)  # #d3bb90 painted path
const DIRT_EDGE := Color(0.761, 0.655, 0.478)  # #c2a77a painted path
const WOOD_LIGHT := Color(0.812, 0.627, 0.412)  # #cfa069 fence/sign wood
const WOOD_MID := Color(0.690, 0.478, 0.275)  # #b07a46 bridge wood
const WOOD_PLANK := Color(0.753, 0.541, 0.322)  # #c08a52 barrel planks
const WOOD_DARK := Color(0.541, 0.373, 0.212)  # #8a5f36 treads/posts
const WOOD_DEEP := Color(0.482, 0.325, 0.188)  # #7b5330 outlines
const WOOD_OUTLINE := Color(0.365, 0.247, 0.169)  # #5d3f2b bridge outline
const ROCK_LIGHT := Color(0.604, 0.627, 0.639)  # #9aa0a3
const ROCK_DARK := Color(0.494, 0.506, 0.533)  # #7e8188
const GRASS_DARK := Color(0.435, 0.682, 0.353)  # #6fae5a
const GRASS_LIGHT := Color(0.561, 0.808, 0.478)  # #8fce7a
const SHADOW := Color(0.173, 0.259, 0.173, 0.18)
const LANTERN_GLOW := Color(1.0, 0.78, 0.42, 0.92)  # warm lantern light
const LANTERN_FRAME := Color(0.26, 0.18, 0.10, 1)   # dark lantern frame
const WATER_REFLECT := Color(0.38, 0.56, 0.62, 0.4) # water reflection tint

const CX := 960  # river route centre x (painted path segment)


func _draw() -> void:
	_draw_pathway()
	_draw_stairs()
	_draw_base_dressing()


## Phase 2 — one designated dirt pathway: bank-path junction south of the
## fence line, running north to the top of the stairs.
func _draw_pathway() -> void:
	# Junction where the river route meets the south-bank path (y=268).
	draw_ellipse(Vector2(CX, 272), float(80), float(21), DIRT_MID, true)
	draw_ellipse(Vector2(CX, 272), float(64), float(15), DIRT_LIGHT, true)
	# Hand-laid dirt ellipses from the junction to the garden road (y=392).
	var step := 0
	var y := 392
	while y >= 284:
		var offset := 4 if step % 2 == 0 else -4
		draw_ellipse(Vector2(CX, y), float(41), float(17), DIRT_MID, true)
		draw_ellipse(Vector2(CX + offset, y), float(30), float(12), DIRT_LIGHT, true)
		# Small edge stones keep the route legible without decorating it.
		if step % 2 == 0:
			draw_ellipse(Vector2(CX - 44, y + 4), float(6), float(3), DIRT_EDGE, true)
		else:
			draw_ellipse(Vector2(CX + 44, y + 4), float(6), float(3), DIRT_EDGE, true)
		y -= 17
		step += 1


## Phase 3 — wooden river stairs: an enchanting riverside landing with plank
## deck, turned newel posts topped with warm lanterns, a balustrade railing and
## handrail, rich treads with risers, continuous stringers, and a water-edge
## beam that casts a gentle reflection into the creek. Same footprint as before
## so the walkable area is unchanged.
func _draw_stairs() -> void:
	# Ground shadow under the whole stair structure.
	draw_ellipse(Vector2(CX, 248), float(96), float(50), SHADOW, true)

	# ---- Landing platform at the water's edge ----
	# Outer beam frame (substantial).
	draw_rect(Rect2(898, 196, 124, 34), WOOD_DEEP, true)          # outer frame
	# Deck planks (4 planks across).
	draw_rect(Rect2(901, 199, 118, 28), WOOD_PLANK, true)          # deck
	# Plank seams across deck.
	draw_rect(Rect2(930, 199, 2, 28), WOOD_DEEP, true)
	draw_rect(Rect2(959, 199, 2, 28), WOOD_DEEP, true)
	draw_rect(Rect2(988, 199, 2, 28), WOOD_DEEP, true)
	# Front water-edge beam (deeper, darker).
	draw_rect(Rect2(898, 226, 124, 3), WOOD_DARK, true)
	draw_rect(Rect2(901, 227, 118, 2), WOOD_DEEP, true)
	# Back beam at the fence line.
	draw_rect(Rect2(898, 196, 124, 3), WOOD_DARK, true)
	# Water reflection hint where the landing meets the creek.
	draw_rect(Rect2(904, 224, 112, 2), WATER_REFLECT, true)

	# ---- Landing newel posts (4 corners, tallest, with decorative caps + lanterns) ----
	for px in [904, 1016]:
		for py in [200, 224]:
			# Post body.
			draw_rect(Rect2(px - 6, py - 6, 12, 12), WOOD_DARK, true)
			# Decorative cap (wider than post).
			draw_rect(Rect2(px - 9, py - 9, 18, 4), WOOD_LIGHT, true)
			draw_circle(Vector2(px, py - 7), 3, WOOD_DEEP)         # cap centre
			# Small lantern hanging from cap.
			draw_rect(Rect2(px - 4, py - 5, 8, 9), LANTERN_FRAME, true)
			draw_circle(Vector2(px, py - 1), 3, LANTERN_GLOW)      # warm glow
			draw_circle(Vector2(px, py - 1), 1.5, Color.WHITE)     # flame centre

	# ---- Stringers: continuous diagonal beams on both sides ----
	draw_polygon(PackedVector2Array([Vector2(898, 226), Vector2(886, 284), Vector2(898, 284), Vector2(910, 226)]), PackedColorArray([WOOD_DARK]))
	draw_polygon(PackedVector2Array([Vector2(1022, 226), Vector2(1034, 284), Vector2(1022, 284), Vector2(1010, 226)]), PackedColorArray([WOOD_DARK]))
	draw_line(Vector2(898, 226), Vector2(898, 284), WOOD_DEEP, 1)
	draw_line(Vector2(1022, 226), Vector2(1022, 284), WOOD_DEEP, 1)
	# Carved profile detail on stringers (subtle).
	draw_line(Vector2(902, 250), Vector2(894, 250), WOOD_LIGHT, 1)
	draw_line(Vector2(1018, 250), Vector2(1026, 250), WOOD_LIGHT, 1)

	# ---- Steps: 4 treads widening toward the path, each with riser ----
	var steps := [
		Rect2(902, 228, 116, 12),
		Rect2(898, 240, 124, 12),
		Rect2(894, 252, 132, 12),
		Rect2(890, 264, 140, 12),
	]
	for i in range(steps.size()):
		var r: Rect2 = steps[i]
		# Tread planks (alternating tone).
		draw_rect(r, WOOD_PLANK if i % 2 == 0 else WOOD_MID, true)
		# Nosing strip at front edge (light, proud).
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 3), WOOD_LIGHT, true)
		# Riser below the tread (darker, gives depth).
		if i < steps.size() - 1:
			var next_y: float = steps[i + 1].position.y
			var riser_h: float = next_y - (r.position.y + r.size.y)
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y, r.size.x, riser_h), WOOD_DARK, true)
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y, r.size.x, 2), WOOD_DEEP, true)
		# Plank seams (2 per tread).
		draw_rect(Rect2(r.position.x + r.size.x / 3.0, r.position.y + 2, 2, 8), WOOD_DEEP, true)
		draw_rect(Rect2(r.position.x + r.size.x * 2.0 / 3.0, r.position.y + 2, 2, 8), WOOD_DEEP, true)

	# ---- Landing railing: newel posts, balusters, handrail ----
	# Balusters along the front of the landing (turned look).
	for bx in [916, 939, 962, 985, 1008]:
		draw_rect(Rect2(bx - 3, 208, 6, 14), WOOD_DARK, true)
		draw_rect(Rect2(bx - 3, 206, 6, 2), WOOD_LIGHT, true)
		draw_rect(Rect2(bx - 2, 220, 4, 2), WOOD_LIGHT, true)   # turned middle
	# Handrail posts on stringers (step levels) with light caps.
	for px in [904, 1016]:
		for py in [210, 222, 234, 246]:
			draw_rect(Rect2(px - 5, py - 4, 10, 26), WOOD_DARK, true)
			draw_rect(Rect2(px - 7, py - 6, 14, 4), WOOD_LIGHT, true)
			draw_circle(Vector2(px, py - 5), 2, WOOD_DEEP)
	# Sloped handrails joining post tops.
	draw_polygon(PackedVector2Array([Vector2(905, 201), Vector2(912, 201), Vector2(919, 282), Vector2(912, 282)]), PackedColorArray([WOOD_MID]))
	draw_line(Vector2(908, 202), Vector2(915, 280), WOOD_DEEP, 1)
	draw_polygon(PackedVector2Array([Vector2(1015, 201), Vector2(1008, 201), Vector2(1001, 282), Vector2(1008, 282)]), PackedColorArray([WOOD_MID]))
	draw_line(Vector2(1012, 202), Vector2(1005, 280), WOOD_DEEP, 1)

	# ---- Water edge: darker band where landing meets creek ----
	draw_rect(Rect2(900, 229, 120, 1), Color(0.30, 0.22, 0.13, 0.7), true)
	# Gentle ripple hint on the water just off the landing.
	draw_ellipse(Vector2(960, 232), float(40), float(3), Color(0.35, 0.5, 0.55, 0.3), false)


## Sparse shoreline dressing at the stair base only (rocks and grass tufts);
## the east-bank rocks, marker rocks and reeds elsewhere are unchanged.
func _draw_base_dressing() -> void:
	# Rock clusters flanking the stair base.
	draw_ellipse(Vector2(876, 286), float(15), float(7), ROCK_LIGHT, true)
	draw_ellipse(Vector2(889, 292), float(9), float(5), ROCK_DARK, true)
	draw_ellipse(Vector2(1044, 288), float(14), float(7), ROCK_LIGHT, true)
	draw_ellipse(Vector2(1032, 294), float(9), float(5), ROCK_DARK, true)
	draw_ellipse(Vector2(894, 210), float(10), float(5), ROCK_LIGHT, true)
	draw_ellipse(Vector2(1026, 212), float(10), float(5), ROCK_DARK, true)
	# Grass tufts at the stringer feet and beside the landing.
	_draw_tuft(Vector2(886, 268))
	_draw_tuft(Vector2(1034, 270))
	_draw_tuft(Vector2(890, 232))


func _draw_tuft(base: Vector2) -> void:
	draw_polygon(PackedVector2Array([base + Vector2(-6, 0), base + Vector2(-2, -11), base + Vector2(1, 0)]), PackedColorArray([GRASS_DARK]))
	draw_polygon(PackedVector2Array([base + Vector2(-1, 0), base + Vector2(2, -13), base + Vector2(5, 0)]), PackedColorArray([GRASS_LIGHT]))
	draw_polygon(PackedVector2Array([base + Vector2(4, 0), base + Vector2(7, -9), base + Vector2(10, 0)]), PackedColorArray([GRASS_DARK]))
