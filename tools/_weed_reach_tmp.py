import re, os
base = "assets/environment/buildings/"
sizes = {}
for f in ["farmhouse_v2.svg", "flower_shop.svg", "greenhouse.svg", "storage_shed.svg", "market_stall.svg"]:
    t = open(base + f, encoding="utf-8").read(600)
    m = re.search(r'width="([\d.]+)"', t); h = re.search(r'height="([\d.]+)"', t)
    sizes[f] = (float(m.group(1)), float(h.group(1))) if m and h else (None, None)
    print(f, sizes[f])
vis = {"farmhouse": (320, 395), "flower_shop": (270, 745), "greenhouse": (1360, 305), "shed": (1620, 505), "market": (1530, 800)}
fmap = {"farmhouse": "farmhouse_v2.svg", "flower_shop": "flower_shop.svg", "greenhouse": "greenhouse.svg", "shed": "storage_shed.svg", "market": "market_stall.svg"}
rects = {}
for k, v in vis.items():
    w, h = sizes[fmap[k]]
    rects[k] = (v[0] - w/2, v[1] - h/2, v[0] + w/2, v[1] + h/2)
weeds = {"north_weeds": (420, 445), "path_weeds": (545, 445), "tree_weeds": (1070, 438),
         "flower_weeds": (425, 735), "east_weeds": (1150, 860), "south_weeds": (835, 965)}
for wid, (x, y) in weeds.items():
    cov = [k for k, r in rects.items() if r[0] <= x <= r[2] and r[1] <= y <= r[3]]
    print(f"{wid:12} ({x},{y}) covered_by_sprite={cov or 'none'}")
