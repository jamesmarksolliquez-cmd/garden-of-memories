extends Node

## Collision Audit Tool - Run from game scene to detect issues

func check_building_collision_alignment() -> void:
	var buildings: Array[Dictionary] = [
		{"id": "farmhouse", "visual": Vector2(320, 395), "collision": Vector2(320, 418), "size": Vector2(228, 124), "door": Vector2(320, 498)},
		{"id": "flower_shop", "visual": Vector2(270, 745), "collision": Vector2(270, 766), "size": Vector2(196, 102), "door": Vector2(270, 836)},
		{"id": "greenhouse", "visual": Vector2(1360, 305), "collision": Vector2(1360, 326), "size": Vector2(220, 104), "door": Vector2(1360, 396)},
		{"id": "shed", "visual": Vector2(1620, 505), "collision": Vector2(1620, 532), "size": Vector2(160, 128), "door": Vector2(1620, 616)},
		{"id": "market", "visual": Vector2(1530, 800), "collision": Vector2(1530, 818), "size": Vector2(212, 106), "door": Vector2(1530, 895)}
	]
	
	for b in buildings:
		var collision_pos: Vector2 = b["collision"]
		var size: Vector2 = b["size"]
		var col_rect: Rect2 = Rect2(collision_pos - size * 0.5, size)
		var door_pos: Vector2 = b["door"]
		
		var door_accessible: bool = not col_rect.has_point(door_pos)
		print("Building: ", b["id"], " - Door accessible: ", door_accessible, " - Collision rect: ", col_rect, " - Door: ", door_pos)
		
		var visual_pos: Vector2 = b["visual"]
		var offset: Vector2 = visual_pos - collision_pos
		print("  Visual-Collision offset: ", offset)

func check_bed_collisions() -> void:
	var plot_positions: Array[Vector2] = [
		Vector2(610, 595), Vector2(760, 595), Vector2(910, 595), Vector2(1060, 595),
		Vector2(610, 730), Vector2(760, 730), Vector2(910, 730), Vector2(1060, 730),
		Vector2(610, 865), Vector2(760, 865), Vector2(910, 865), Vector2(1060, 865)
	]
	
	for i in range(plot_positions.size()):
		var pos: Vector2 = plot_positions[i]
		var col_rect: Rect2 = Rect2(pos + Vector2(-46, 1 - 25), Vector2(92, 50))
		print("Bed ", i, " at ", pos, " - Collider: ", col_rect)

func check_prop_collisions() -> void:
	var tree_positions: Array[Vector2] = [
		Vector2(140, 410), Vector2(1140, 290), Vector2(1785, 740),
		Vector2(465, 310), Vector2(1700, 360), Vector2(155, 1080),
		Vector2(150, 910), Vector2(1420, 660),
		Vector2(90, 300), Vector2(1825, 295), Vector2(1820, 1070)
	]
	for pos in tree_positions:
		var col_rect: Rect2 = Rect2(pos + Vector2(-13, -4 - 10), Vector2(26, 20))
		print("Tree at ", pos, " - Collider: ", col_rect)

func check_fence_collisions() -> void:
	print("Perimeter fences (horizontal at y=1170):")
	for fx in [120, 240, 1680, 1800]:
		var col_rect: Rect2 = Rect2(Vector2(fx, 1170) + Vector2(-52.5, -8), Vector2(105, 16))
		print("  Fence at ", fx, " - Collider: ", col_rect)
	for fx in [540, 660, 780, 900, 1020, 1140]:
		var col_rect: Rect2 = Rect2(Vector2(fx, 1170) + Vector2(-52.5, -8), Vector2(105, 16))
		print("  Fence at ", fx, " - Collider: ", col_rect)
	
	print("Side fences (vertical at x=36, x=1884):")
	for fy in [700, 830, 960]:
		for fx in [36, 1884]:
			var col_rect: Rect2 = Rect2(Vector2(fx, fy) + Vector2(-8, -48), Vector2(16, 96))
			print("  Fence at ", fx, ",", fy, " - Collider: ", col_rect)

func check_riverside_fences() -> void:
	print("Riverside fences (west run x=0-892, east run x=1028-1920 at y=246):")
	print("  West run blocker: ", Rect2(Vector2(446, 250), Vector2(892, 18)))
	print("  East run blocker: ", Rect2(Vector2(1474, 250), Vector2(892, 18)))
	print("  Gap for river stairs: x=892 to x=1028 (136px wide)")

func check_boundary_collisions() -> void:
	print("World boundaries:")
	print("  Top: ", Rect2(Vector2(-32, -32), Vector2(1984, 64)))
	print("  Bottom: ", Rect2(Vector2(-32, 1248), Vector2(1984, 64)))
	print("  Left: ", Rect2(Vector2(-32, -32), Vector2(64, 1344)))
	print("  Right: ", Rect2(Vector2(1888, -32), Vector2(64, 1344)))

func check_creek_blocker() -> void:
	print("Creek blocker: ", Rect2(Vector2(0, 103), Vector2(1920, 90)))

func run_full_audit() -> void:
	print("=== COLLISION AUDIT ===")
	print()
	print("--- Building Collision Alignment ---")
	check_building_collision_alignment()
	print()
	print("--- Garden Bed Collisions ---")
	check_bed_collisions()
	print()
	print("--- Tree/Prop Collisions ---")
	check_prop_collisions()
	print()
	print("--- Fence Collisions ---")
	check_fence_collisions()
	print()
	print("--- Riverside Fences ---")
	check_riverside_fences()
	print()
	print("--- World Boundaries ---")
	check_boundary_collisions()
	print()
	print("--- Creek Blocker ---")
	check_creek_blocker()
	print()
	print("=== AUDIT COMPLETE ===")

func _ready() -> void:
	run_full_audit()
	get_tree().quit(0)