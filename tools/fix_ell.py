p = r"C:\Users\ASUS\Desktop\My Gardening Games4\scripts/water_station.gd"
s = open(p).read()
repl = [
("station_body.draw_ellipse(base_center, Vector2(68, 24), OUTLINE_COLOR, OUTLINE_WIDTH)",
 "station_body.draw_ellipse(base_center, 68.0, 24.0, STONE_HIGHLIGHT, true)"),
("station_body.draw_ellipse(base_center + Vector2(0, -2), Vector2(54, 17), OUTLINE_COLOR, 2.0)",
 "station_body.draw_ellipse(base_center + Vector2(0, -2), 54.0, 17.0, WOOD_MID, true)"),
("station_body.draw_ellipse(Vector2(20, -56), Vector2(44, 13), OUTLINE_COLOR, OUTLINE_WIDTH)",
 "station_body.draw_ellipse(Vector2(20, -56), 44.0, 13.0, WOOD_LIGHT, true)"),
("station_body.draw_ellipse(Vector2(20, -56), Vector2(36, 9), OUTLINE_COLOR, OUTLINE_WIDTH)",
 "station_body.draw_ellipse(Vector2(20, -56), 36.0, 9.0, WATER_DEEP, true)"),
("station_body.draw_ellipse(Vector2(20, -57), Vector2(26, 5), OUTLINE_COLOR, OUTLINE_WIDTH)",
 "station_body.draw_ellipse(Vector2(20, -57), 26.0, 5.0, WATER_LIGHT, true)"),
]
for a, b in repl:
    if a in s:
        s = s.replace(a, b)
open(p, "w").write(s)
print("ok")
