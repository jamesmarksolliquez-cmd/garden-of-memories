p = r"C:\Users\ASUS\Desktop\My Gardening Games4\scripts/water_station.gd"
lines = open(p).read().splitlines()
out = []
for l in lines:
    if "draw_rect(" in l and l.rstrip().endswith("true)"):
        l = l.rstrip()[:-len("true)")] + ")"
    out.append(l)
open(p, "w").write("\n".join(out) + "\n")
print("ok")
