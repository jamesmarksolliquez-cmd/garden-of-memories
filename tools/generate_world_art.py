"""Garden of Memories â€” World Art Suite (Phases 2-8).

Generates cohesive, original top-down 3/4 SVG artwork with one shared
palette, one shared outline weight and one shared light direction
(sun from upper-left). Every asset is deterministic and local.

Run:  python tools/generate_world_art.py
"""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"

# ---------------------------------------------------------------- palette
INK = "#3b2a1f"
INK_SOFT = "#5a4231"
WOOD = "#b07a46"
WOOD_DARK = "#7b5330"
WOOD_LIGHT = "#cfa069"
GRASS = "#8fb877"
GRASS_DARK = "#6d9a5c"
GRASS_LIGHT = "#a9cd8d"
LEAF = "#5d9455"
LEAF_DARK = "#3f6b40"
LEAF_LIGHT = "#84b96c"
STONE = "#a8ada3"
STONE_DARK = "#6f766c"
CREAM = "#f8efd9"
WARM = "#f0cf92"


def save_svg(rel_path: str, content: str) -> None:
    target = ASSETS / rel_path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(content.strip() + "\n", encoding="utf-8")
    print("wrote", rel_path)


def svg(w: int, h: int, body: str) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="0 0 {w} {h}">\n{body.strip()}\n</svg>'
    )


def rng(seed: int) -> random.Random:
    return random.Random(seed)


# ================================================================ GROUND
def generate_ground() -> None:
    """Meadow base: layered shade patches, thousands of deterministic grass
    blades, moss, soil variation and a soft sun-vignette. No repetition
    because every tuft is placed with a seeded generator."""
    r = rng(20240612)
    blades = []
    for _ in range(2600):
        x = r.uniform(0, 1920)
        y = r.uniform(0, 1280)
        h = r.uniform(5, 13)
        lean = r.uniform(-3.6, 3.6)
        col = r.choice(["#7fa96a", "#8eb774", "#6f9a5c", "#9cc180", "#78a363"])
        w = r.uniform(1.3, 2.3)
        blades.append(
            f'<path d="M{x:.0f} {y:.0f} q{lean:.1f} {-h*0.6:.1f} {lean*1.7:.1f} {-h:.1f}" '
            f'stroke="{col}" stroke-width="{w:.1f}" stroke-linecap="round" opacity="{r.uniform(0.35, 0.72):.2f}" fill="none"/>'
        )
    stones = []
    for _ in range(140):
        x = r.uniform(30, 1890)
        y = r.uniform(40, 1240)
        stones.append(
            f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r.uniform(2,5):.1f}" ry="{r.uniform(1.4,3.2):.1f}" '
            f'fill="{r.choice(["#b9b09a","#a7a796","#c9c0a8"])}" opacity="{r.uniform(0.25,0.5):.2f}"/>'
        )
    flowers = []
    for _ in range(320):
        x = r.uniform(20, 1900)
        y = r.uniform(40, 1250)
        col = r.choice(["#fff6dc", "#f7d6de", "#f5dc84", "#dcd1f5", "#f2b9c6"])
        flowers.append(
            f'<g transform="translate({x:.0f},{y:.0f})" opacity="{r.uniform(0.55,0.95):.2f}">'
            f'<path d="M0 1v5" stroke="#5f8a4a" stroke-width="1.2" stroke-linecap="round"/>'
            f'<circle cx="-1.8" cy="-0.6" r="1.7" fill="{col}"/><circle cx="1.8" cy="-0.6" r="1.7" fill="{col}"/>'
            f'<circle cx="0" cy="-2.2" r="1.7" fill="{col}"/><circle cx="0" cy="1" r="1.6" fill="{col}"/>'
            f'<circle cx="0" cy="-0.6" r="0.9" fill="#e8b545"/></g>'
        )
    body = f"""
<defs>
 <linearGradient id="meadow" x1="0" y1="0" x2="0.25" y2="1">
  <stop offset="0" stop-color="#a9cd8c"/>
  <stop offset="0.45" stop-color="#9cc17f"/>
  <stop offset="1" stop-color="#84ac6b"/>
 </linearGradient>
 <radialGradient id="sun" cx="0.3" cy="0.2" r="0.95">
  <stop offset="0" stop-color="#f6f8d8" stop-opacity="0.34"/>
  <stop offset="0.5" stop-color="#e8efc0" stop-opacity="0.10"/>
  <stop offset="1" stop-color="#e8efc0" stop-opacity="0"/>
 </radialGradient>
 <radialGradient id="patch" cx="0.5" cy="0.5" r="0.5">
  <stop offset="0" stop-color="#d4e3b0" stop-opacity="0.5"/>
  <stop offset="1" stop-color="#d4e3b0" stop-opacity="0"/>
 </radialGradient>
</defs>
<rect width="1920" height="1280" fill="url(#meadow)"/>
<!-- broad soft colour variation so the field never looks flat -->
<ellipse cx="330" cy="470" rx="330" ry="220" fill="#b3d394" opacity="0.35"/>
<ellipse cx="1420" cy="360" rx="300" ry="210" fill="#93b97b" opacity="0.30"/>
<ellipse cx="900" cy="1040" rx="420" ry="240" fill="#8fb379" opacity="0.28"/>
<ellipse cx="1700" cy="980" rx="260" ry="220" fill="#a5c98a" opacity="0.30"/>
<ellipse cx="220" cy="1120" rx="260" ry="170" fill="#9dc184" opacity="0.26"/>
<rect width="1920" height="1280" fill="url(#sun)"/>
{' '.join(blades)}
{' '.join(stones)}
{' '.join(flowers)}
"""
    save_svg("backgrounds/garden_day.svg", svg(1920, 1280, body))

    # ---- path overlay: organic packed earth, stepping stones, edges
    r2 = rng(777)
    pebbles = []
    for _ in range(520):
        x = r2.uniform(0, 1920)
        y = r2.uniform(0, 1280)
        pebbles.append(
            f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r2.uniform(1.5,4):.1f}" ry="{r2.uniform(1,2.6):.1f}" '
            f'fill="{r2.choice(["#e8d8b4","#d3bb90","#c2a77a"])}" opacity="{r2.uniform(0.25,0.55):.2f}"/>'
        )
    path_d = " ".join([
        "M 320 492 L 320 556 Q 320 590 356 590 L 496 590",
        "M 496 388 Q 496 388 520 388 L 1340 388 Q 1360 388 1360 408",
        "M 496 388 L 496 1056 Q 496 1078 518 1078",
        "M 960 388 L 960 236",
        "M 560 268 L 1170 268",
        "M 1224 412 Q 1224 388 1246 388",
        "M 1224 412 L 1224 636",
        "M 1224 772 L 1224 1056 Q 1224 1078 1246 1078",
        "M 1224 598 Q 1224 598 1246 598 L 1618 598",
        "M 1224 902 Q 1224 902 1246 902 L 1532 902",
        "M 496 848 Q 496 848 474 848 L 294 848 Q 272 848 272 870",
        "M 272 870 L 272 1056 Q 272 1078 294 1078",
        "M 294 1078 L 1510 1078 Q 1532 1078 1532 1056",
        "M 1532 1056 L 1532 924 Q 1532 902 1510 902",
    ])
    body2 = f"""
<defs>
 <linearGradient id="pathFill" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#e6d2a8"/>
  <stop offset="0.55" stop-color="#d9bf92"/>
  <stop offset="1" stop-color="#c5a678"/>
 </linearGradient>
 <filter id="soft" x="-10%" y="-10%" width="120%" height="120%">
  <feGaussianBlur stdDeviation="5"/>
 </filter>
</defs>
<!-- soft grass transition, blurred so no hard ring appears -->
<path d="{path_d}" fill="none" stroke="#a4c085" stroke-width="86" stroke-linecap="round" stroke-linejoin="round" opacity="0.35" filter="url(#soft)"/>
<!-- damp earth shoulder -->
<path d="{path_d}" fill="none" stroke="#b99b6d" stroke-width="74" stroke-linecap="round" stroke-linejoin="round" opacity="0.7"/>
<!-- main gravel -->
<path d="{path_d}" fill="none" stroke="url(#pathFill)" stroke-width="64" stroke-linecap="round" stroke-linejoin="round"/>
<!-- sun-worn centre, narrow and subtle -->
<path d="{path_d}" fill="none" stroke="#f1e2c0" stroke-width="20" stroke-linecap="round" stroke-linejoin="round" opacity="0.32"/>
<!-- scattered wear patches instead of continuous ruts -->
<g stroke="#bda079" stroke-width="3" stroke-linecap="round" opacity="0.28">
 <path d="M 500 470 v40 M 504 620 v46 M 500 800 v44 M 1228 470 v38 M 1232 700 v40 M 1228 960 v40"/>
</g>
{' '.join(pebbles)}
"""
    save_svg("environment/paths/garden_paths.svg", svg(1920, 1280, body2))

    # ---- soft ambient occlusion decals placed under objects at runtime
    save_svg(
        "environment/decorations/shadow_soft.svg",
        svg(128, 64, """
<defs><radialGradient id="ao" cx="0.5" cy="0.5" r="0.5">
 <stop offset="0" stop-color="#243a24" stop-opacity="0.42"/>
 <stop offset="0.6" stop-color="#243a24" stop-opacity="0.20"/>
 <stop offset="1" stop-color="#243a24" stop-opacity="0"/>
</radialGradient></defs>
<ellipse cx="64" cy="32" rx="62" ry="30" fill="url(#ao)"/>
"""),
    )


# ================================================================ GRASS PROPS
def generate_grass_props() -> None:
    """Distinct vegetation sprites so the ground never reads as a flat sheet."""
    save_svg(
        "environment/grass/tuft_small.svg",
        svg(48, 32, f"""
<g stroke-linecap="round" fill="none">
 <path d="M12 28 q-4-10 -1-16" stroke="{GRASS_DARK}" stroke-width="2.6"/>
 <path d="M17 29 q1-12 5-18" stroke="{GRASS}" stroke-width="2.8"/>
 <path d="M23 28 q4-10 8-13" stroke="{GRASS_LIGHT}" stroke-width="2.4"/>
 <path d="M29 29 q2-8 6-10" stroke="{GRASS}" stroke-width="2.2"/>
 <path d="M35 29 q3-7 7-9" stroke="{GRASS_DARK}" stroke-width="2"/>
</g>"""),
    )
    save_svg(
        "environment/grass/tuft_tall.svg",
        svg(64, 56, f"""
<ellipse cx="32" cy="52" rx="18" ry="4" fill="#2f4630" opacity="0.20"/>
<g stroke-linecap="round" fill="none">
 <path d="M14 52 q-6-18 -2-30" stroke="{GRASS_DARK}" stroke-width="3"/>
 <path d="M21 53 q-2-24 3-38" stroke="{GRASS}" stroke-width="3.2"/>
 <path d="M28 53 q1-28 4-42" stroke="{GRASS_LIGHT}" stroke-width="3.2"/>
 <path d="M35 53 q4-24 9-34" stroke="{GRASS}" stroke-width="3"/>
 <path d="M42 52 q7-18 12-24" stroke="{GRASS_DARK}" stroke-width="2.8"/>
 <path d="M48 52 q8-12 13-15" stroke="{GRASS}" stroke-width="2.4"/>
</g>
<g fill="#f7ecc4"><circle cx="16" cy="22" r="2"/><circle cx="49" cy="26" r="1.8"/></g>"""),
    )
    save_svg(
        "environment/grass/clover_patch.svg",
        svg(56, 34, f"""
<g fill="{LEAF}" stroke="{LEAF_DARK}" stroke-width="1.2">
 <g transform="translate(14,20)"><circle cx="0" cy="-4" r="4"/><circle cx="4" cy="0" r="4"/><circle cx="0" cy="4" r="4"/><circle cx="-4" cy="0" r="4"/></g>
 <g transform="translate(32,16)"><circle cx="0" cy="-3.4" r="3.4"/><circle cx="3.4" cy="0" r="3.4"/><circle cx="0" cy="3.4" r="3.4"/><circle cx="-3.4" cy="0" r="3.4"/></g>
 <g transform="translate(44,24)"><circle cx="0" cy="-3" r="3"/><circle cx="3" cy="0" r="3"/><circle cx="0" cy="3" r="3"/><circle cx="-3" cy="0" r="3"/></g>
</g>"""),
    )
    save_svg(
        "environment/grass/weed_patch.svg",
        svg(72, 60, f"""
<ellipse cx="36" cy="54" rx="22" ry="5" fill="#2f4630" opacity="0.22"/>
<g fill="none" stroke-linecap="round">
 <path d="M36 54 q-14-10 -18-26" stroke="#7a8f4a" stroke-width="3"/>
 <path d="M36 54 q-6-16 -2-30" stroke="#8ba354" stroke-width="3.2"/>
 <path d="M36 54 q6-16 4-30" stroke="#7a8f4a" stroke-width="3"/>
 <path d="M36 54 q16-10 20-24" stroke="#6f8344" stroke-width="3"/>
</g>
<g fill="#9bb35c" stroke="#6b7f3f" stroke-width="1.4">
 <ellipse cx="17" cy="28" rx="6" ry="3.4" transform="rotate(-30 17 28)"/>
 <ellipse cx="34" cy="22" rx="6" ry="3.4" transform="rotate(-8 34 22)"/>
 <ellipse cx="41" cy="24" rx="6" ry="3.4" transform="rotate(14 41 24)"/>
 <ellipse cx="56" cy="30" rx="6" ry="3.4" transform="rotate(30 56 30)"/>
</g>
<g fill="#c9bc6a"><circle cx="22" cy="18" r="2"/><circle cx="50" cy="20" r="2"/></g>"""),
    )
    save_svg(
        "environment/grass/wildflower_patch.svg",
        svg(64, 40, f"""
<g stroke="#5f8a4a" stroke-width="1.6" stroke-linecap="round">
 <path d="M14 34 V22"/><path d="M30 36 V20"/><path d="M46 34 V24"/>
</g>
<g>
 <g transform="translate(14,19)"><circle cx="-3" cy="-2" r="3.4" fill="#f6b6c8"/><circle cx="3" cy="-2" r="3.4" fill="#f6b6c8"/><circle cx="0" cy="-6" r="3.4" fill="#f9cbd8"/><circle cx="0" cy="2" r="3.2" fill="#f6b6c8"/><circle cx="0" cy="-2" r="1.8" fill="#f2cb58"/></g>
 <g transform="translate(30,16)"><circle cx="-3" cy="-2" r="3.4" fill="#f8eab2"/><circle cx="3" cy="-2" r="3.4" fill="#f8eab2"/><circle cx="0" cy="-6" r="3.4" fill="#fff4cf"/><circle cx="0" cy="2" r="3.2" fill="#f8eab2"/><circle cx="0" cy="-2" r="1.8" fill="#e9ac3f"/></g>
 <g transform="translate(46,21)"><circle cx="-3" cy="-2" r="3" fill="#d9c9f4"/><circle cx="3" cy="-2" r="3" fill="#d9c9f4"/><circle cx="0" cy="-6" r="3" fill="#e7dcfa"/><circle cx="0" cy="2" r="2.8" fill="#d9c9f4"/><circle cx="0" cy="-2" r="1.6" fill="#efc14e"/></g>
</g>
<g fill="{LEAF_LIGHT}"><ellipse cx="10" cy="30" rx="5" ry="2.6" transform="rotate(-25 10 30)"/><ellipse cx="50" cy="30" rx="5" ry="2.6" transform="rotate(20 50 30)"/></g>"""),
    )
    save_svg(
        "environment/grass/fallen_leaves.svg",
        svg(64, 30, """
<g stroke="#8a6a32" stroke-width="1.2">
 <path d="M12 18 q7-9 14-3 q-6 8-14 3 Z" fill="#d9a24a"/>
 <path d="M30 12 q8-7 14 0 q-6 7-14 0 Z" fill="#c47a3e"/>
 <path d="M40 22 q6-6 12-1 q-5 7-12 1 Z" fill="#e0b757"/>
 <path d="M8 12 q5-5 9-1 q-4 5-9 1 Z" fill="#b96a3a"/>
</g>"""),
    )
    save_svg(
        "environment/grass/grass_roll.svg",
        svg(96, 40, f"""
<rect x="6" y="14" width="84" height="18" rx="9" fill="{GRASS}" stroke="{GRASS_DARK}" stroke-width="2.4"/>
<ellipse cx="90" cy="23" rx="7" ry="9" fill="#9fc884" stroke="{GRASS_DARK}" stroke-width="2"/>
<path d="M14 16 q4-8 9-10 M30 15 q3-7 8-9 M48 16 q4-8 9-10 M66 15 q3-7 8-9" stroke="{GRASS_DARK}" stroke-width="2" fill="none" stroke-linecap="round"/>"""),
    )


# ================================================================ WATER
def generate_water() -> None:
    """Flowing creek: layered current bands, foam lines, bank stones,
    reeds, gravel shoreline and a slow-moving highlight layer."""
    r = rng(4242)
    current = []
    for i in range(46):
        x = r.uniform(0, 1920)
        y = r.uniform(70, 200)
        ln = r.uniform(40, 140)
        current.append(
            f'<path d="M{x:.0f} {y:.0f} q{ln*0.25:.0f} -6 {ln*0.5:.0f} 0 t{ln*0.5:.0f} 0" fill="none" '
            f'stroke="#d9f6f7" stroke-width="{r.uniform(1.6,3.4):.1f}" stroke-linecap="round" opacity="{r.uniform(0.18,0.5):.2f}"/>'
        )
    bank = []
    for i in range(70):
        x = r.uniform(0, 1920)
        y = r.choice([r.uniform(150, 190), r.uniform(52, 78)])
        bank.append(
            f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r.uniform(4,13):.1f}" ry="{r.uniform(2.6,7):.1f}" '
            f'fill="{r.choice(["#a9ada2","#8f968c","#bfc2b5","#7d857c"])}" stroke="#6b736a" stroke-width="1.2"/>'
        )
    reeds = []
    for i in range(34):
        x = r.uniform(20, 1900)
        y = r.choice([r.uniform(168, 186), r.uniform(62, 80)])
        flip = -1 if y > 120 else 1
        reeds.append(
            f'<g transform="translate({x:.0f},{y:.0f})">'
            f'<path d="M0 0 q-3 {flip*-12} -1 {flip*-26} M4 0 q3 {flip*-14} 6 {flip*-24} M-4 0 q-6 {flip*-10} -8 {flip*-20}" '
            f'stroke="#6f9453" stroke-width="2" fill="none" stroke-linecap="round"/>'
            f'<ellipse cx="-0.5" cy="{flip*-28}" rx="2.4" ry="5" fill="#a3864f"/></g>'
        )
    pads = []
    for i in range(9):
        x = r.uniform(120, 1820)
        y = r.uniform(92, 168)
        pads.append(
            f'<g transform="translate({x:.0f},{y:.0f})">'
            f'<path d="M0 0 m-11 0 a11 8 0 1 0 11 -1 l0 1 Z" fill="#5f9a5a" stroke="#3f6e40" stroke-width="1.6"/>'
            + (f'<circle cx="0" cy="-1" r="4" fill="#f7d9e2"/>' if i % 3 == 0 else "")
            + "</g>"
        )
    # Build the bank bands as explicit closed shapes whose top and bottom
    # edges are feathered with a vertical alpha gradient. SVG <mask>/clipPath
    # is unreliable across SVG rasterisers (it silently erased the whole
    # creek), so every band is a plain filled path with its own gradient.
    top_edge = "M-20 66 Q260 50 520 66 T1040 60 T1560 66 T1940 58"
    bot_edge = "M-20 200 Q260 206 520 200 T1040 206 T1560 200 T1940 204"
    body = f"""
<defs>
 <linearGradient id="deep" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#4f9fae"/>
  <stop offset="0.5" stop-color="#63c2cc"/>
  <stop offset="1" stop-color="#3f8c9c"/>
 </linearGradient>
 <!-- Upper bank: solid at the water line, fading out to transparent at y=0 -->
 <linearGradient id="bankFadeTop" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#9cbb7c" stop-opacity="0"/>
  <stop offset="0.45" stop-color="#9cbb7c" stop-opacity="0.85"/>
  <stop offset="1" stop-color="#a8c786" stop-opacity="1"/>
 </linearGradient>
 <!-- Lower bank: solid at the water line, fading out to transparent at y=250 -->
 <linearGradient id="bankFadeBot" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#a8c786" stop-opacity="1"/>
  <stop offset="0.55" stop-color="#9cbb7c" stop-opacity="0.85"/>
  <stop offset="1" stop-color="#9cbb7c" stop-opacity="0"/>
 </linearGradient>
 <linearGradient id="gravelFade" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#cfc09b" stop-opacity="1"/>
  <stop offset="1" stop-color="#c0b18c" stop-opacity="1"/>
 </linearGradient>
</defs>
<!-- grassy banks (feathered into the meadow) -->
<path d="{top_edge} L1940 0 L-20 0 Z" fill="url(#bankFadeTop)"/>
<path d="{bot_edge} L1940 250 L-20 250 Z" fill="url(#bankFadeBot)"/>
<!-- wet gravel shoulder -->
<path d="M-20 78 Q260 60 520 78 T1040 72 T1560 78 T1940 70 L1940 190 Q1560 202 1040 196 T-20 198 Z" fill="url(#gravelFade)"/>
<!-- water body -->
<path d="M-20 86 Q260 70 520 86 T1040 80 T1560 86 T1940 78 L1940 182 Q1560 196 1040 190 T-20 190 Z" fill="url(#deep)"/>
<!-- deeper mid channel -->
<path d="M-20 120 Q260 108 520 120 T1040 114 T1560 120 T1940 112 L1940 156 Q1560 166 1040 162 T-20 162 Z" fill="#3a8494" opacity="0.55"/>
<!-- reflective sky band -->
<path d="M-20 98 Q260 84 520 98 T1040 92 T1560 98 T1940 90 L1940 106 Q1560 114 1040 108 T-20 110 Z" fill="#b6eef2" opacity="0.45"/>
{' '.join(current)}
<!-- shoreline waterlines -->
<path d="M-20 88 Q260 72 520 88 T1040 82 T1560 88 T1940 80" fill="none" stroke="#eafaf9" stroke-width="3" opacity="0.5"/>
<path d="M-20 186 Q1560 198 1940 188" fill="none" stroke="#2f6f7e" stroke-width="4" opacity="0.35"/>
{' '.join(bank)}
{' '.join(reeds)}
{' '.join(pads)}
"""
    save_svg("environment/water/creek.svg", svg(1920, 250, body))

    r2 = rng(99)
    rip = []
    for i in range(26):
        x = r2.uniform(0, 1920)
        y = r2.uniform(92, 172)
        rip.append(
            f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r2.uniform(6,16):.1f}" ry="{r2.uniform(1.4,3):.1f}" '
            f'fill="none" stroke="#e9fcfb" stroke-width="{r2.uniform(1.2,2.2):.1f}" opacity="{r2.uniform(0.25,0.6):.2f}"/>'
        )
    save_svg("environment/water/creek_ripples.svg", svg(1920, 250, "\n".join(rip)))

    # expanding ripples used when the bucket dips
    rings = []
    for i in range(3):
        rings.append(
            f'<ellipse cx="64" cy="32" rx="{18+i*11}" ry="{7+i*4.2}" fill="none" stroke="#eafcfb" '
            f'stroke-width="{2.6-i*0.6:.1f}" opacity="{0.9-i*0.25:.2f}"/>'
        )
    save_svg("environment/water/bucket_ripple.svg", svg(128, 64, "\n".join(rings)))

    # splash droplets
    drops = []
    r3 = rng(5)
    for _ in range(9):
        x = 64 + r3.uniform(-26, 26)
        y = 32 + r3.uniform(-14, 10)
        drops.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r3.uniform(1.6,3.4):.1f}" fill="#d9f7fa" opacity="0.85"/>')
    save_svg("environment/water/splash.svg", svg(128, 64, "\n".join(drops)))


# ================================================================ BUILDINGS
def _timber_frame(w, h) -> str:
    return ""


def generate_buildings() -> None:
    # ---------------------------------------------------------- FARMHOUSE
    body = f"""
<defs>
 <linearGradient id="fhWall" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fbf0d4"/><stop offset="1" stop-color="#e6cb98"/></linearGradient>
 <linearGradient id="fhRoof" x1="0" y1="0" x2="0.2" y2="1"><stop stop-color="#d07e5e"/><stop offset="0.55" stop-color="#b35f4b"/><stop offset="1" stop-color="#8a4438"/></linearGradient>
 <linearGradient id="fhGlass" x1="0" y1="0" x2="0.4" y2="1"><stop stop-color="#d9f0ea"/><stop offset="1" stop-color="#8dbdb7"/></linearGradient>
</defs>
<ellipse cx="170" cy="286" rx="150" ry="20" fill="#2c422c" opacity="0.26"/>
<!-- porch shadow -->
<rect x="66" y="236" width="208" height="16" rx="8" fill="#5b4a33" opacity="0.22"/>
<!-- chimney -->
<path d="M236 54 h34 v70 h-34 z" fill="#b0a693" stroke="#5f5749" stroke-width="3.4"/>
<path d="M232 50 h42 v10 h-42 z" fill="#978d7a" stroke="#5f5749" stroke-width="3"/>
<g stroke="#8d8471" stroke-width="1.6" opacity="0.8">
 <path d="M236 70 h34 M236 88 h34 M236 106 h34 M250 54 v18 M266 70 v18 M242 88 v18 M258 106 v16"/>
</g>
<path d="M262 30 q-8 -12 4 -18 q10 -6 6 -16" fill="none" stroke="#e9e2d4" stroke-width="5" stroke-linecap="round" opacity="0.55"/>
<!-- walls -->
<path d="M56 128 L170 52 L284 128 V250 H56 Z" fill="url(#fhWall)" stroke="#6c4b36" stroke-width="5" stroke-linejoin="round"/>
<!-- timber corner posts -->
<path d="M56 132 v116 M284 132 v116 M58 132 h-8 M282 132 h8" stroke="#8a5f3c" stroke-width="7" stroke-linecap="round"/>
<!-- roof: two planes with shingle rows -->
<path d="M34 130 L170 30 L306 130 L294 146 L170 54 L46 146 Z" fill="url(#fhRoof)" stroke="#5b362d" stroke-width="5" stroke-linejoin="round"/>
<g stroke="#e9a488" stroke-width="2" opacity="0.55">
 <path d="M78 106 L170 42 L262 106 M96 94 L170 48 L244 94 M114 82 L170 54 L226 82"/>
</g>
<path d="M34 130 L306 130" stroke="#7a4034" stroke-width="4" opacity="0.6"/>
<!-- attic gable window -->
<circle cx="170" cy="92" r="16" fill="url(#fhGlass)" stroke="#6c4b36" stroke-width="4"/>
<path d="M170 76 V108 M154 92 H186" stroke="#f8ecd0" stroke-width="2.6"/>
<path d="M160 84 Q166 79 172 82" fill="none" stroke="#ffffff" stroke-width="2" opacity="0.6" stroke-linecap="round"/>
<!-- flower boxes + windows -->
<g>
 <rect x="72" y="158" width="46" height="42" rx="4" fill="url(#fhGlass)" stroke="#6c4b36" stroke-width="4"/>
 <path d="M95 158 V200 M72 179 H118" stroke="#f8ecd0" stroke-width="2.6"/>
 <rect x="66" y="196" width="58" height="12" rx="3" fill="#9c6c45" stroke="#583c28" stroke-width="2.4"/>
 <g fill="#e8797e"><circle cx="76" cy="194" r="5"/><circle cx="90" cy="192" r="5.5"/><circle cx="104" cy="194" r="5"/><circle cx="116" cy="193" r="4.4"/></g>
 <g fill="#f3d06a"><circle cx="76" cy="194" r="2"/><circle cx="90" cy="192" r="2.2"/><circle cx="104" cy="194" r="2"/></g>
</g>
<g>
 <rect x="222" y="158" width="46" height="42" rx="4" fill="url(#fhGlass)" stroke="#6c4b36" stroke-width="4"/>
 <path d="M245 158 V200 M222 179 H268" stroke="#f8ecd0" stroke-width="2.6"/>
 <rect x="216" y="196" width="58" height="12" rx="3" fill="#9c6c45" stroke="#583c28" stroke-width="2.4"/>
 <g fill="#f0b0c8"><circle cx="226" cy="194" r="5"/><circle cx="240" cy="192" r="5.5"/><circle cx="254" cy="194" r="5"/><circle cx="266" cy="193" r="4.4"/></g>
 <g fill="#f3d06a"><circle cx="226" cy="194" r="2"/><circle cx="240" cy="192" r="2.2"/><circle cx="254" cy="194" r="2"/></g>
</g>
<!-- porch, door and steps -->
<path d="M126 160 Q170 132 214 160 V250 H126 Z" fill="#8f5c3b" stroke="#533626" stroke-width="4.4"/>
<rect x="134" y="166" width="30" height="76" rx="3" fill="#a06c47"/>
<rect x="176" y="166" width="30" height="76" rx="3" fill="#a06c47"/>
<path d="M142 176 h14 v20 h-14 z M184 176 h14 v20 h-14 z" fill="#d6efe8" stroke="#6d5136" stroke-width="2"/>
<circle cx="212" cy="204" r="4" fill="#f3d485" stroke="#8a6a2b" stroke-width="1.4"/>
<!-- door lamp -->
<path d="M222 168 v8" stroke="#6c4b36" stroke-width="2.6"/>
<rect x="214" y="176" width="16" height="18" rx="4" fill="#ffe8a4" stroke="#614632" stroke-width="2.6"/>
<circle cx="222" cy="185" r="4" fill="#fff6cf"/>
<!-- stone steps -->
<rect x="112" y="246" width="116" height="14" rx="5" fill="#d6c7a6" stroke="#7a6c55" stroke-width="3"/>
<rect x="120" y="256" width="100" height="12" rx="4" fill="#c4b492" stroke="#7a6c55" stroke-width="3"/>
<!-- climbing ivy -->
<g fill="{LEAF}" stroke="{LEAF_DARK}" stroke-width="1.2" opacity="0.95">
 <circle cx="62" cy="150" r="5"/><circle cx="70" cy="162" r="4.4"/><circle cx="60" cy="174" r="4.8"/><circle cx="68" cy="186" r="4.2"/>
</g>
"""
    save_svg("environment/buildings/farmhouse_v2.svg", svg(340, 300, body))

    # ---------------------------------------------------------- GREENHOUSE
    panes = []
    for i in range(4):
        panes.append(f'<path d="M{i*46+42} 96 L{i*46+65} 66" stroke="#f2fbf7" stroke-width="2.4" opacity="0.7"/>')
    body = f"""
<defs>
 <linearGradient id="ghGlass" x1="0" y1="0" x2="0.3" y2="1">
  <stop stop-color="#dcf3ea" stop-opacity="0.96"/><stop offset="1" stop-color="#96c9b7" stop-opacity="0.94"/>
 </linearGradient>
 <linearGradient id="ghRoof" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#7d9a7d"/><stop offset="1" stop-color="#4f6a52"/></linearGradient>
</defs>
<ellipse cx="140" cy="252" rx="120" ry="16" fill="#2c422c" opacity="0.24"/>
<!-- brick plinth -->
<rect x="26" y="214" width="228" height="26" rx="4" fill="#b47b60" stroke="#5f4033" stroke-width="3.6"/>
<g stroke="#8d5c46" stroke-width="1.6" opacity="0.8">
 <path d="M26 226 h228 M52 214 v26 M96 214 v26 M140 214 v26 M184 214 v26 M228 214 v26"/>
</g>
<!-- glasshouse -->
<path d="M30 124 L140 46 L250 124 V216 H30 Z" fill="url(#ghGlass)" stroke="#4f6351" stroke-width="4.4" stroke-linejoin="round"/>
<!-- interior planting -->
<g fill="#4c8452">
 <ellipse cx="66" cy="196" rx="20" ry="15"/><ellipse cx="92" cy="202" rx="15" ry="11"/>
 <ellipse cx="188" cy="196" rx="20" ry="15"/><ellipse cx="214" cy="202" rx="14" ry="10"/>
</g>
<g fill="#f0c95d"><circle cx="66" cy="186" r="4.4"/><circle cx="188" cy="187" r="4.4"/></g>
<!-- glazing bars -->
<path d="M140 48 V216 M84 86 V214 M196 86 V214 M32 124 H248" stroke="#5a6e59" stroke-width="4.6"/>
{' '.join(panes)}
<!-- hipped roof ridge -->
<path d="M16 126 L140 36 L264 126 L254 140 L140 56 L26 140 Z" fill="url(#ghRoof)" stroke="#40563f" stroke-width="4.6" stroke-linejoin="round"/>
<path d="M140 36 V58" stroke="#8ea58d" stroke-width="3" stroke-linecap="round"/>
<!-- double doors -->
<rect x="110" y="140" width="60" height="76" rx="4" fill="#7c563d" stroke="#4e3627" stroke-width="4"/>
<rect x="116" y="146" width="22" height="46" rx="2" fill="#c6e6db" stroke="#5f7a68" stroke-width="2"/>
<rect x="142" y="146" width="22" height="46" rx="2" fill="#c6e6db" stroke="#5f7a68" stroke-width="2"/>
<circle cx="132" cy="184" r="2.6" fill="#f0d17d"/><circle cx="148" cy="184" r="2.6" fill="#f0d17d"/>
<!-- step -->
<rect x="98" y="214" width="84" height="12" rx="4" fill="#d6c7a6" stroke="#7a6c55" stroke-width="2.8"/>
"""
    save_svg("environment/buildings/greenhouse.svg", svg(280, 280, body))

    # ---------------------------------------------------------- STORAGE SHED
    body = f"""
<defs>
 <linearGradient id="shWall" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#e0b67f"/><stop offset="1" stop-color="#b7894f"/></linearGradient>
 <linearGradient id="shRoof" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#6f8d6d"/><stop offset="1" stop-color="#476349"/></linearGradient>
</defs>
<ellipse cx="110" cy="212" rx="96" ry="14" fill="#2c422c" opacity="0.24"/>
<path d="M30 92 L110 30 L190 92 V204 H30 Z" fill="url(#shWall)" stroke="#5f4432" stroke-width="4.6" stroke-linejoin="round"/>
<!-- vertical plank lines -->
<g stroke="#9a7346" stroke-width="1.8" opacity="0.7">
 <path d="M48 96 v106 M66 96 v106 M84 96 v106 M102 96 v106 M120 96 v106 M138 96 v106 M156 96 v106 M174 96 v106"/>
</g>
<!-- roof -->
<path d="M16 94 L110 22 L204 94 L194 106 L110 40 L26 106 Z" fill="url(#shRoof)" stroke="#3b5140" stroke-width="4.6" stroke-linejoin="round"/>
<g stroke="#8fae8b" stroke-width="1.8" opacity="0.6"><path d="M42 76 L110 32 L178 76 M56 66 L110 40 L164 66"/></g>
<!-- barn door -->
<rect x="80" y="120" width="60" height="84" rx="3" fill="#8a5f3f" stroke="#4f3524" stroke-width="4"/>
<path d="M84 124 L136 200 M136 124 L84 200" stroke="#6d4a31" stroke-width="3"/>
<path d="M80 120 h60" stroke="#5d3d28" stroke-width="3"/>
<circle cx="130" cy="162" r="3.2" fill="#efd086" stroke="#8a6a2b" stroke-width="1.2"/>
<!-- side window -->
<rect x="42" y="118" width="26" height="28" rx="3" fill="#bcd9d2" stroke="#5f4432" stroke-width="3"/>
<path d="M55 118 V146 M42 132 H68" stroke="#f2e1be" stroke-width="2"/>
<!-- leaning tools -->
<path d="M170 204 L184 132" stroke="#a1713f" stroke-width="4" stroke-linecap="round"/>
<path d="M184 132 l-8 -2 l4 12 Z" fill="#b7c4c9" stroke="#526068" stroke-width="2"/>
<rect x="166" y="196" width="26" height="22" rx="3" fill="#c08a52" stroke="#5f4029" stroke-width="2.4"/>
<circle cx="168" cy="182" r="7" fill="#5e98b0" stroke="#3c6272" stroke-width="2.2"/>
"""
    save_svg("environment/buildings/storage_shed.svg", svg(220, 226, body))

    # ---------------------------------------------------------- MARKET HALL
    stripes = []
    for i in range(8):
        stripes.append(f'<rect x="{36+i*30}" y="104" width="15" height="30" fill="#fbf0d6"/>')
    crates = []
    for cx, cols in [(62, ["#e98443", "#dc574b", "#e6be4c"]), (198, ["#d95663", "#6ca058", "#e78e46"])]:
        crates.append(
            f'<rect x="{cx-30}" y="168" width="60" height="34" rx="4" fill="#a4714a" stroke="#583c28" stroke-width="3"/>'
            f'<path d="M{cx-30} 184 h60" stroke="#7f5333" stroke-width="1.8"/>'
        )
        for i, c in enumerate(cols):
            crates.append(f'<circle cx="{cx-19+i*18}" cy="164" r="8.4" fill="{c}" stroke="#5a3a22" stroke-width="2"/>')
    body = f"""
<defs>
 <linearGradient id="mkWall" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#f7e6c0"/><stop offset="1" stop-color="#cfab76"/></linearGradient>
 <linearGradient id="mkRoof" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#b2604b"/><stop offset="1" stop-color="#8b4437"/></linearGradient>
</defs>
<ellipse cx="140" cy="232" rx="126" ry="16" fill="#2c422c" opacity="0.24"/>
<path d="M34 96 L140 28 L246 96 V214 H34 Z" fill="url(#mkWall)" stroke="#684a35" stroke-width="4.6" stroke-linejoin="round"/>
<!-- timber braces -->
<path d="M40 100 v112 M240 100 v112 M114 40 v54 M166 40 v54" stroke="#8e6440" stroke-width="5" stroke-linecap="round"/>
<path d="M22 98 L140 18 L258 98 L248 112 L140 38 L32 112 Z" fill="url(#mkRoof)" stroke="#5f342c" stroke-width="4.6" stroke-linejoin="round"/>
{' '.join(stripes)}
<path d="M32 104 H248 V134 Q140 148 32 134 Z" fill="none" stroke="#64372d" stroke-width="3.6"/>
<path d="M32 134 q13 10 26 0 q13 10 26 0 q13 10 26 0 q13 10 26 0 q13 10 26 0 q13 10 26 0 q13 10 26 0 q13 10 26 0" fill="#b45949" stroke="#64372d" stroke-width="2.4"/>
<!-- sign -->
<rect x="96" y="60" width="88" height="26" rx="13" fill="#f8efd9" stroke="#6a4a33" stroke-width="3"/>
<circle cx="118" cy="73" r="7" fill="#e2a23c"/><circle cx="140" cy="73" r="5.4" fill="#6ca058"/><circle cx="160" cy="73" r="6.4" fill="#d95663"/>
<!-- door + windows -->
<path d="M118 140 Q140 122 162 140 V214 H118 Z" fill="#7c5238" stroke="#4f3424" stroke-width="4"/>
<circle cx="154" cy="178" r="3.2" fill="#f3d485"/>
<rect x="54" y="140" width="38" height="30" rx="3" fill="#c6e2da" stroke="#684a35" stroke-width="3.4"/>
<rect x="188" y="140" width="38" height="30" rx="3" fill="#c6e2da" stroke="#684a35" stroke-width="3.4"/>
{''.join(crates)}
"""
    save_svg("environment/buildings/market_stall.svg", svg(280, 260, body))

    # ---------------------------------------------------------- FLOWER SHOP
    body = f"""
<defs>
 <linearGradient id="fsWall" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fbf3e4"/><stop offset="1" stop-color="#e2d2b8"/></linearGradient>
 <linearGradient id="fsRoof" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#9389ad"/><stop offset="1" stop-color="#655a80"/></linearGradient>
</defs>
<ellipse cx="130" cy="226" rx="112" ry="15" fill="#2c422c" opacity="0.24"/>
<path d="M32 104 L130 34 L228 104 V206 H32 Z" fill="url(#fsWall)" stroke="#5c515d" stroke-width="4.6" stroke-linejoin="round"/>
<!-- striped awning over the shop front -->
<path d="M18 106 L130 24 L242 106 L232 118 L130 44 L28 118 Z" fill="url(#fsRoof)" stroke="#48405c" stroke-width="4.6" stroke-linejoin="round"/>
<g>
 <rect x="46" y="112" width="168" height="24" rx="4" fill="#c4697e" stroke="#7a3f4e" stroke-width="3"/>
 <g fill="#fbeedb"><rect x="60" y="112" width="16" height="24"/><rect x="100" y="112" width="16" height="24"/><rect x="140" y="112" width="16" height="24"/><rect x="180" y="112" width="16" height="24"/></g>
 <path d="M46 136 q10 10 21 0 q10 10 21 0 q10 10 21 0 q10 10 21 0 q10 10 21 0 q10 10 21 0 q10 10 21 0 q10 10 21 0" fill="#c4697e" stroke="#7a3f4e" stroke-width="2.2"/>
</g>
<!-- round sign with a rose -->
<circle cx="130" cy="80" r="16" fill="#f9ecca" stroke="#6d5642" stroke-width="3"/>
<g fill="#e06e84"><circle cx="130" cy="74" r="5.4"/><circle cx="135" cy="80" r="5.4"/><circle cx="130" cy="86" r="5.4"/><circle cx="125" cy="80" r="5.4"/></g>
<circle cx="130" cy="80" r="3.4" fill="#f6cf6a"/>
<!-- arched door -->
<path d="M106 148 Q130 128 154 148 V206 H106 Z" fill="#7fa492" stroke="#4b685a" stroke-width="4"/>
<circle cx="146" cy="180" r="3.2" fill="#f3d485"/>
<!-- window displays -->
<rect x="52" y="146" width="40" height="36" rx="4" fill="#bfe0d8" stroke="#5c515d" stroke-width="3.4"/>
<rect x="168" y="146" width="40" height="36" rx="4" fill="#bfe0d8" stroke="#5c515d" stroke-width="3.4"/>
<rect x="46" y="180" width="52" height="12" rx="3" fill="#94674a" stroke="#563c28" stroke-width="2.4"/>
<rect x="162" y="180" width="52" height="12" rx="3" fill="#94674a" stroke="#563c28" stroke-width="2.4"/>
<g fill="#eb8297"><circle cx="60" cy="178" r="5.4"/><circle cx="74" cy="176" r="6"/><circle cx="88" cy="178" r="5.4"/></g>
<g fill="#f0c858"><circle cx="176" cy="178" r="5.4"/><circle cx="190" cy="176" r="6"/><circle cx="204" cy="178" r="5.4"/></g>
<g fill="#8f6ab0"><circle cx="60" cy="178" r="2"/><circle cx="74" cy="176" r="2.2"/><circle cx="176" cy="178" r="2"/><circle cx="190" cy="176" r="2.2"/></g>
<!-- potted flowers by the door -->
<path d="M50 212 h20 l-3 14 h-14 Z" fill="#b96c4d" stroke="#6f3d2b" stroke-width="2.2"/>
<g fill="#e06e84"><circle cx="56" cy="206" r="4.6"/><circle cx="64" cy="204" r="4.6"/><circle cx="60" cy="200" r="4.6"/></g>
<path d="M190 212 h20 l-3 14 h-14 Z" fill="#b96c4d" stroke="#6f3d2b" stroke-width="2.2"/>
<g fill="#f0c858"><circle cx="196" cy="206" r="4.6"/><circle cx="204" cy="204" r="4.6"/><circle cx="200" cy="200" r="4.6"/></g>
"""
    save_svg("environment/buildings/flower_shop.svg", svg(260, 240, body))


def _noop():
    return None


# ================================================================ TREES
def _leaf_cluster(cx, cy, rad, base, dark, light, r, count=26) -> str:
    out = []
    out.append(f'<circle cx="{cx}" cy="{cy}" r="{rad}" fill="{base}" stroke="{dark}" stroke-width="3"/>')
    for _ in range(count):
        a = r.uniform(0, math.tau)
        d = r.uniform(0, rad * 0.82)
        x = cx + math.cos(a) * d
        y = cy + math.sin(a) * d * 0.86
        rr = r.uniform(rad * 0.16, rad * 0.3)
        col = light if (x < cx and y < cy) else base
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{rr:.1f}" fill="{col}" opacity="0.85"/>')
    # rim light on the sun side
    out.append(
        f'<path d="M{cx-rad*0.72:.0f} {cy-rad*0.2:.0f} a{rad*0.75:.0f} {rad*0.75:.0f} 0 0 1 {rad*0.6:.0f} {-rad*0.62:.0f}" '
        f'fill="none" stroke="{light}" stroke-width="4" stroke-linecap="round" opacity="0.55"/>'
    )
    return "\n".join(out)


def generate_trees() -> None:
    # --- old apple tree (broad canopy, gnarled trunk, fruit)
    r = rng(11)
    canopy = "\n".join([
        _leaf_cluster(88, 92, 52, "#5f9350", "#3f6b40", "#83b96b", r, 22),
        _leaf_cluster(146, 86, 48, "#62974f", "#3f6b40", "#8ac071", r, 20),
        _leaf_cluster(116, 56, 50, "#6ba257", "#3f6b40", "#95ca7a", r, 22),
        _leaf_cluster(70, 132, 38, "#578a4a", "#3f6b40", "#7cb166", r, 16),
        _leaf_cluster(168, 130, 36, "#578a4a", "#3f6b40", "#7cb166", r, 16),
    ])
    apples = []
    for ax, ay in [(70, 78), (104, 62), (140, 74), (162, 104), (92, 116), (128, 122), (58, 110)]:
        apples.append(
            f'<circle cx="{ax}" cy="{ay}" r="7.4" fill="#d94b45" stroke="#96322f" stroke-width="2"/>'
            f'<circle cx="{ax-2.4}" cy="{ay-2.6}" r="2.2" fill="#f9a89c" opacity="0.85"/>'
        )
    body = f"""
<ellipse cx="118" cy="206" rx="62" ry="13" fill="#2c422c" opacity="0.24"/>
<!-- trunk & roots -->
<path d="M100 208 q-4-40 2-70 q2-14 -6-24 l12 -4 q10 12 10 28 q0 34 6 70 Z" fill="#8a6142" stroke="#4f3524" stroke-width="3.6" stroke-linejoin="round"/>
<path d="M96 206 q-14 4 -22 8 M104 208 q-10 6 -12 10 M120 206 q14 2 22 8 M116 208 q10 6 12 10" fill="none" stroke="#4f3524" stroke-width="3" stroke-linecap="round"/>
<path d="M106 150 q-16-10 -26-30 M112 148 q16-12 24-34" fill="none" stroke="#7c573c" stroke-width="5" stroke-linecap="round"/>
<!-- bark detail -->
<path d="M104 170 q3 12 1 30 M114 168 q-2 14 1 32" fill="none" stroke="#6d4a31" stroke-width="2" stroke-linecap="round" opacity="0.8"/>
{canopy}
{''.join(apples)}
"""
    save_svg("environment/trees/old_apple_tree.svg", svg(236, 220, body))

    # --- pear tree (taller, narrower, pale gold fruit)
    r = rng(23)
    canopy = "\n".join([
        _leaf_cluster(90, 74, 42, "#6ba15b", "#3f6b40", "#96c97c", r, 18),
        _leaf_cluster(122, 104, 44, "#63985a", "#3f6b40", "#8dc175", r, 18),
        _leaf_cluster(86, 128, 38, "#5b8f52", "#3f6b40", "#83b76b", r, 16),
        _leaf_cluster(140, 58, 34, "#72a860", "#3f6b40", "#9ed083", r, 14),
    ])
    pears = []
    for ax, ay in [(76, 96), (104, 118), (128, 86), (146, 110), (92, 64)]:
        pears.append(
            f'<path d="M{ax} {ay-7} q6 3 5 9 q-1 8 -5 9 q-4 -1 -5 -9 q-1 -6 5 -9 Z" fill="#e0c25c" stroke="#9c7f2d" stroke-width="1.8"/>'
            f'<path d="M{ax} {ay-8} q2 -4 4 -5" fill="none" stroke="#6d5a25" stroke-width="1.6" stroke-linecap="round"/>'
        )
    body = f"""
<ellipse cx="112" cy="200" rx="52" ry="11" fill="#2c422c" opacity="0.24"/>
<path d="M104 202 q-3-46 4-84 q2-12 -4-18 l10 -3 q8 10 7 22 q-3 40 2 83 Z" fill="#8f6749" stroke="#4f3524" stroke-width="3.4" stroke-linejoin="round"/>
<path d="M100 200 q-14 4 -20 8 M116 200 q12 4 18 8" fill="none" stroke="#4f3524" stroke-width="2.8" stroke-linecap="round"/>
<path d="M108 138 q-14-14 -20-34 M114 136 q12-16 18-36" fill="none" stroke="#7c573c" stroke-width="4.4" stroke-linecap="round"/>
{canopy}
{''.join(pears)}
"""
    save_svg("environment/trees/pear_tree.svg", svg(220, 212, body))

    # --- flowering tree (blossom canopy, pink)
    r = rng(31)
    canopy = "\n".join([
        _leaf_cluster(86, 84, 46, "#e8a7b8", "#b06a80", "#f6c9d4", r, 22),
        _leaf_cluster(130, 74, 42, "#e39fb2", "#b06a80", "#f4c3cf", r, 20),
        _leaf_cluster(108, 46, 42, "#eeb2c1", "#b06a80", "#fbd9e1", r, 20),
    ])
    petals = []
    r2 = rng(77)
    for _ in range(18):
        px = r2.uniform(52, 168)
        py = r2.uniform(40, 130)
        petals.append(f'<ellipse cx="{px:.0f}" cy="{py:.0f}" rx="3" ry="2" fill="#fff2f6" opacity="0.8"/>')
    body = f"""
<ellipse cx="110" cy="198" rx="48" ry="11" fill="#2c422c" opacity="0.24"/>
<path d="M102 200 q-3-42 3-74 q2-10 -4-16 l10 -3 q8 10 7 20 q-3 38 2 73 Z" fill="#8a6142" stroke="#4f3524" stroke-width="3.4" stroke-linejoin="round"/>
<path d="M98 198 q-12 4 -18 8 M118 198 q12 4 18 8" fill="none" stroke="#4f3524" stroke-width="2.8" stroke-linecap="round"/>
<path d="M106 130 q-14-12 -20-30 M114 128 q12-14 18-32" fill="none" stroke="#7c573c" stroke-width="4.2" stroke-linecap="round"/>
{canopy}
{''.join(petals)}
"""
    save_svg("environment/trees/flowering_tree.svg", svg(216, 208, body))

    # --- pine (layered conifer)
    tiers = []
    for i, (y, w) in enumerate([(52, 34), (78, 44), (106, 54), (136, 64)]):
        tiers.append(
            f'<path d="M112 {y} l-{w} {40} q{w*0.3} 8 {w*0.6} 0 l{w*0.6} 0 q{w*0.3} 8 {w*0.6} 0 Z" '
            f'fill="{["#4d7d55","#457150","#3d674a","#365d43"][i]}" stroke="#2c4a37" stroke-width="3" stroke-linejoin="round"/>'
        )
    body = f"""
<ellipse cx="112" cy="196" rx="46" ry="11" fill="#2c422c" opacity="0.24"/>
<rect x="105" y="160" width="14" height="40" rx="4" fill="#7c573c" stroke="#4f3524" stroke-width="3"/>
{''.join(tiers)}
<path d="M112 30 v26" stroke="#365d43" stroke-width="3" stroke-linecap="round"/>
<g fill="#6f9a63" opacity="0.6">
 <path d="M92 74 q-8 10 -12 18 M132 74 q8 10 12 18 M84 108 q-10 12 -14 22 M140 108 q10 12 14 22"/>
</g>
"""
    save_svg("environment/trees/pine_tree.svg", svg(224, 206, body))

    # --- birch (light bark, airy canopy) for variety
    r = rng(53)
    canopy = "\n".join([
        _leaf_cluster(96, 62, 38, "#8ab86e", "#4f7c46", "#b3d894", r, 18),
        _leaf_cluster(124, 88, 34, "#84b268", "#4f7c46", "#acd28d", r, 16),
        _leaf_cluster(84, 96, 30, "#7dab61", "#4f7c46", "#a5cb86", r, 14),
    ])
    body = f"""
<ellipse cx="104" cy="196" rx="42" ry="10" fill="#2c422c" opacity="0.22"/>
<path d="M99 198 q-2-46 4-92 l9 -2 q-2 48 2 94 Z" fill="#e6ddc8" stroke="#8d8471" stroke-width="3.2" stroke-linejoin="round"/>
<g stroke="#5c5347" stroke-width="2.4" stroke-linecap="round">
 <path d="M101 178 h11 M100 160 h13 M102 142 h11 M103 124 h10 M104 108 h9"/>
</g>
{canopy}
"""
    save_svg("environment/trees/birch_tree.svg", svg(208, 206, body))


# ================================================================ BUSHES / ROCKS / PROPS
def generate_props() -> None:
    save_svg(
        "environment/decorations/bush_green.svg",
        svg(96, 74, f"""
<ellipse cx="48" cy="64" rx="38" ry="9" fill="#2c422c" opacity="0.22"/>
<circle cx="30" cy="46" r="19" fill="#5b8b53" stroke="#3e643a" stroke-width="3.2"/>
<circle cx="66" cy="46" r="19" fill="#5b8b53" stroke="#3e643a" stroke-width="3.2"/>
<circle cx="48" cy="34" r="22" fill="#6ea062" stroke="#3e643a" stroke-width="3.2"/>
<circle cx="43" cy="26" r="10" fill="#8cbd7b" opacity="0.65"/>
<g fill="#4f7c48"><ellipse cx="26" cy="40" rx="5" ry="3"/><ellipse cx="70" cy="40" rx="5" ry="3"/></g>
"""),
    )
    save_svg(
        "environment/decorations/bush_flowering.svg",
        svg(96, 74, f"""
<ellipse cx="48" cy="64" rx="38" ry="9" fill="#2c422c" opacity="0.22"/>
<circle cx="30" cy="46" r="19" fill="#5b8b53" stroke="#3e643a" stroke-width="3.2"/>
<circle cx="66" cy="46" r="19" fill="#5b8b53" stroke="#3e643a" stroke-width="3.2"/>
<circle cx="48" cy="34" r="22" fill="#6ea062" stroke="#3e643a" stroke-width="3.2"/>
<g fill="#f7c6cf"><circle cx="28" cy="38" r="5.4"/><circle cx="48" cy="24" r="6"/><circle cx="66" cy="38" r="5.4"/><circle cx="46" cy="46" r="4.6"/></g>
<g fill="#f6d15d"><circle cx="28" cy="38" r="2.2"/><circle cx="48" cy="24" r="2.4"/><circle cx="66" cy="38" r="2.2"/></g>
"""),
    )
    save_svg(
        "environment/decorations/rock_mossy.svg",
        svg(88, 66, f"""
<ellipse cx="44" cy="56" rx="34" ry="8" fill="#2c422c" opacity="0.24"/>
<path d="M12 50 Q14 20 44 17 Q74 20 76 50 Q44 58 12 50 Z" fill="{STONE}" stroke="{STONE_DARK}" stroke-width="3.2" stroke-linejoin="round"/>
<path d="M20 44 Q24 26 44 23 Q60 25 66 40" fill="none" stroke="#c3c8bd" stroke-width="3" stroke-linecap="round" opacity="0.8"/>
<path d="M24 24 Q38 17 52 24 Q42 30 26 29 Z" fill="#6e995d" opacity="0.95"/>
<path d="M30 27 q6-3 12-1" stroke="#8cbd7b" stroke-width="2" fill="none" stroke-linecap="round"/>
"""),
    )
    save_svg(
        "environment/decorations/rock_small.svg",
        svg(48, 36, f"""
<ellipse cx="24" cy="30" rx="18" ry="4.4" fill="#2c422c" opacity="0.22"/>
<path d="M7 27 Q9 12 24 10 Q39 12 41 27 Q24 32 7 27 Z" fill="{STONE}" stroke="{STONE_DARK}" stroke-width="2.6" stroke-linejoin="round"/>
<path d="M13 24 Q16 14 26 12" fill="none" stroke="#c3c8bd" stroke-width="2.2" stroke-linecap="round" opacity="0.8"/>
"""),
    )
    save_svg(
        "environment/fences/fence_h.svg",
        svg(136, 56, f"""
<rect x="6" y="22" width="124" height="8" rx="3" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<rect x="6" y="36" width="124" height="8" rx="3" fill="{WOOD}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<g fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.6">
 <path d="M14 8 l8 0 l0 40 l-8 0 Z"/><path d="M64 8 l8 0 l0 40 l-8 0 Z"/><path d="M114 8 l8 0 l0 40 l-8 0 Z"/>
</g>
<g fill="#e0bb84" opacity="0.55"><rect x="14" y="8" width="3" height="40"/><rect x="64" y="8" width="3" height="40"/><rect x="114" y="8" width="3" height="40"/></g>
"""),
    )
    save_svg(
        "environment/fences/fence_v.svg",
        svg(56, 136, f"""
<rect x="22" y="6" width="8" height="124" rx="3" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<rect x="36" y="6" width="8" height="124" rx="3" fill="{WOOD}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<g fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.6">
 <path d="M8 14 l0 8 l40 0 l0 -8 Z"/><path d="M8 64 l0 8 l40 0 l0 -8 Z"/><path d="M8 114 l0 8 l40 0 l0 -8 Z"/>
</g>
"""),
    )
    save_svg(
        "environment/decorations/garden_bench.svg",
        svg(112, 60, f"""
<ellipse cx="56" cy="52" rx="44" ry="7" fill="#2c422c" opacity="0.22"/>
<rect x="10" y="14" width="92" height="9" rx="4" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<rect x="10" y="26" width="92" height="9" rx="4" fill="{WOOD}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<rect x="8" y="38" width="96" height="10" rx="4" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.6"/>
<g fill="{WOOD_DARK}"><rect x="16" y="48" width="7" height="10" rx="2"/><rect x="89" y="48" width="7" height="10" rx="2"/></g>
"""),
    )
    save_svg(
        "environment/decorations/festival_arch.svg",
        svg(196, 176, f"""
<rect x="26" y="46" width="16" height="122" rx="5" fill="{WOOD}" stroke="#543822" stroke-width="3.4"/>
<rect x="154" y="46" width="16" height="122" rx="5" fill="{WOOD}" stroke="#543822" stroke-width="3.4"/>
<path d="M20 60 Q98 2 176 60" fill="none" stroke="{WOOD_LIGHT}" stroke-width="15" stroke-linecap="round"/>
<path d="M20 60 Q98 2 176 60" fill="none" stroke="#5b8e57" stroke-width="9" stroke-dasharray="11 9" stroke-linecap="round"/>
<g>
 <circle cx="52" cy="38" r="8" fill="#f6c756" stroke="#a8792a" stroke-width="1.8"/>
 <circle cx="98" cy="20" r="9" fill="#ea788d" stroke="#a04a5e" stroke-width="1.8"/>
 <circle cx="144" cy="38" r="8" fill="#f6c756" stroke="#a8792a" stroke-width="1.8"/>
 <circle cx="34" cy="74" r="7" fill="#ffe28a" stroke="#a8792a" stroke-width="1.6"/>
 <circle cx="162" cy="74" r="7" fill="#ffe28a" stroke="#a8792a" stroke-width="1.6"/>
</g>
<g fill="#fff6dc" opacity="0.85"><circle cx="74" cy="30" r="3"/><circle cx="122" cy="30" r="3"/></g>
"""),
    )
    save_svg(
        "environment/decorations/garden_sign.svg",
        svg(76, 96, f"""
<ellipse cx="38" cy="88" rx="20" ry="5" fill="#2c422c" opacity="0.22"/>
<rect x="33" y="34" width="10" height="52" rx="4" fill="{WOOD}" stroke="{WOOD_DARK}" stroke-width="2.6"/>
<path d="M12 14 H64 Q70 14 70 20 V42 Q70 48 64 48 H12 Q6 48 6 42 V20 Q6 14 12 14 Z" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.8"/>
<g fill="#6b4a2e"><rect x="18" y="24" width="34" height="4" rx="2"/><rect x="18" y="33" width="24" height="4" rx="2"/></g>
<circle cx="61" cy="31" r="4" fill="#8c5f3f"/>
"""),
    )
    save_svg(
        "environment/decorations/compost_bin.svg",
        svg(96, 84, f"""
<ellipse cx="48" cy="76" rx="36" ry="7" fill="#2c422c" opacity="0.22"/>
<path d="M16 28 H80 L74 72 Q48 78 22 72 Z" fill="#8f6749" stroke="#4f3524" stroke-width="3.2" stroke-linejoin="round"/>
<g stroke="#6d4a31" stroke-width="2.2"><path d="M26 30 L29 72 M40 30 L41 74 M56 30 L55 74 M70 30 L67 72"/></g>
<rect x="12" y="20" width="72" height="12" rx="5" fill="#a1713f" stroke="#4f3524" stroke-width="2.8"/>
<g fill="#6e995d"><ellipse cx="36" cy="18" rx="8" ry="5"/><ellipse cx="58" cy="17" rx="7" ry="4.6"/></g>
<circle cx="36" cy="15" r="2.6" fill="#9ad06a"/><circle cx="58" cy="14" r="2.4" fill="#9ad06a"/>
"""),
    )
    save_svg(
        "environment/decorations/water_station.svg",
        svg(104, 108, f"""
<ellipse cx="52" cy="98" rx="38" ry="8" fill="#2c422c" opacity="0.24"/>
<!-- timber stand -->
<g fill="{WOOD}" stroke="{WOOD_DARK}" stroke-width="2.8">
 <rect x="12" y="52" width="10" height="44" rx="3"/><rect x="82" y="52" width="10" height="44" rx="3"/>
</g>
<rect x="8" y="44" width="88" height="12" rx="5" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.8"/>
<!-- barrel -->
<path d="M26 34 H78 Q84 46 82 66 Q80 86 52 88 Q24 86 22 66 Q20 46 26 34 Z" fill="#c08a52" stroke="#5f4029" stroke-width="3.2" stroke-linejoin="round"/>
<path d="M27 46 H77 M25 62 H79" stroke="#7e8188" stroke-width="3.4" stroke-linecap="round"/>
<ellipse cx="52" cy="35" rx="26" ry="7" fill="#6ccade" stroke="#377787" stroke-width="2.6"/>
<path d="M32 35 Q52 28 72 35" fill="none" stroke="#e2fbff" stroke-width="2.2" stroke-linecap="round" opacity="0.9"/>
<ellipse cx="60" cy="38" rx="4.4" ry="1.8" fill="#e2fbff" opacity="0.7"/>
<!-- tap -->
<path d="M22 58 h-8 v10" fill="none" stroke="#6b7378" stroke-width="4" stroke-linecap="round"/>
<rect x="12" y="66" width="5" height="7" rx="2" fill="#8d969b"/>
"""),
    )
    save_svg(
        "environment/decorations/trellis.svg",
        svg(96, 128, f"""
<g stroke="{WOOD_DARK}" stroke-width="2.4" fill="none">
 <path d="M14 118 V18 M82 118 V18 M14 30 H82 M14 58 H82 M14 86 H82"/>
</g>
<g stroke="{WOOD}" stroke-width="3.4" stroke-linecap="round">
 <path d="M14 118 V18 M82 118 V18 M14 30 H82 M14 58 H82 M14 86 H82"/>
</g>
<g fill="{LEAF}" stroke="{LEAF_DARK}" stroke-width="1.2">
 <circle cx="30" cy="40" r="7"/><circle cx="52" cy="32" r="6"/><circle cx="66" cy="52" r="7"/>
 <circle cx="36" cy="70" r="6.4"/><circle cx="58" cy="80" r="6"/><circle cx="26" cy="96" r="6"/>
</g>
<g fill="#e8797e"><circle cx="30" cy="40" r="3"/><circle cx="66" cy="52" r="3"/><circle cx="36" cy="70" r="2.6"/></g>
<g fill="#f0c858"><circle cx="52" cy="32" r="2.6"/><circle cx="58" cy="80" r="2.4"/></g>
"""),
    )
    save_svg(
        "environment/decorations/wheelbarrow_prop.svg",
        svg(96, 78, f"""
<ellipse cx="48" cy="70" rx="36" ry="6" fill="#2c422c" opacity="0.2"/>
<path d="M18 26 L6 20 M18 34 L8 34" stroke="#7d5430" stroke-width="3.2" stroke-linecap="round"/>
<path d="M17 22 H67 L59 46 H27 Z" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.6" stroke-linejoin="round"/>
<path d="M28 46 L21 62 M57 46 L69 56" stroke="{WOOD_DARK}" stroke-width="3" stroke-linecap="round"/>
<circle cx="72" cy="58" r="9" fill="#5b6664" stroke="#344344" stroke-width="2.6"/>
<circle cx="72" cy="58" r="3" fill="#e2e9e9"/>
<g fill="#6e995d"><ellipse cx="38" cy="20" rx="10" ry="6"/><ellipse cx="52" cy="18" rx="9" ry="5.4"/></g>
"""),
    )
    save_svg(
        "environment/decorations/bridge_wood.svg",
        svg(180, 168, f"""
<rect x="26" y="18" width="128" height="136" rx="8" fill="#5e412c" opacity="0.22"/>
<rect x="30" y="14" width="120" height="140" rx="7" fill="{WOOD}" stroke="#5d3f2b" stroke-width="4"/>
<g stroke="{WOOD_DARK}" stroke-width="3">
 <path d="M32 32 H148 M32 50 H148 M32 68 H148 M32 86 H148 M32 104 H148 M32 122 H148 M32 140 H148"/>
</g>
<rect x="20" y="8" width="13" height="150" rx="5" fill="{WOOD_LIGHT}" stroke="#5d3f2b" stroke-width="3.4"/>
<rect x="147" y="8" width="13" height="150" rx="5" fill="{WOOD_LIGHT}" stroke="#5d3f2b" stroke-width="3.4"/>
"""),
    )


# ================================================================ SOIL / BEDS
def generate_beds() -> None:
    def bed(dry: bool) -> str:
        soil = "#7a5136" if dry else "#5a3b2a"
        soil_hi = "#8f6242" if dry else "#6b4732"
        frame = "#b4804d" if dry else "#a27041"
        frame_edge = "#5f4029" if dry else "#523723"
        shimmer = ""
        if not dry:
            shimmer = (
                '<g stroke="#8bc8d4" stroke-width="2.2" stroke-linecap="round" opacity="0.5">'
                '<path d="M38 34 H62"/><path d="M92 51 H118"/><path d="M50 66 H74"/></g>'
            )
        clods = []
        r = rng(9 if dry else 19)
        for _ in range(26):
            x = r.uniform(24, 120)
            y = r.uniform(26, 74)
            clods.append(
                f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r.uniform(1.6,3.4):.1f}" ry="{r.uniform(1.2,2.4):.1f}" '
                f'fill="{r.choice(["#8a5c3e","#6b4530","#96684a"])}" opacity="{r.uniform(0.3,0.65):.2f}"/>'
            )
        return f"""
<defs>
 <linearGradient id="bedSoil" x1="0" y1="0" x2="0" y2="1">
  <stop stop-color="{soil_hi}"/><stop offset="1" stop-color="{soil}"/>
 </linearGradient>
 <!-- soft contact shadow under the raised frame -->
 <rect x="6" y="18" width="132" height="72" rx="11" fill="#22331f" opacity="0.26"/>
</defs>
<!-- outer timber frame -->
<rect x="8" y="10" width="128" height="72" rx="9" fill="{frame}" stroke="{frame_edge}" stroke-width="3.4"/>
<g stroke="{frame_edge}" stroke-width="1.4" opacity="0.5">
 <path d="M34 10 v72 M62 10 v72 M90 10 v72 M118 10 v72"/>
</g>
<!-- sunlit top lip of the frame -->
<rect x="8" y="10" width="128" height="5" rx="3" fill="#dcb079" opacity="0.9"/>
<!-- raised tilled soil mound (lighter, catches the sun) -->
<rect x="15" y="17" width="114" height="58" rx="5" fill="#a87a4e"/>
<rect x="17" y="19" width="110" height="54" rx="4" fill="url(#bedSoil)"/>
<!-- inner recess shadow so the soil sits BELOW the timber -->
<path d="M17 19 h110 v5 q-55 5 -110 0 Z" fill="#2b1a0c" opacity="0.45"/>
<!-- ridges: brightly lit crests between the furrows -->
<g stroke="#c08f5c" stroke-width="6" stroke-linecap="round" opacity="0.95">
 <path d="M24 25 H120"/><path d="M24 42 H120"/><path d="M24 59 H120"/><path d="M24 73 H120"/>
</g>
<!-- furrows: deep shadow grooves -->
<g stroke="#3a2413" stroke-width="4.4" stroke-linecap="round" opacity="0.9">
 <path d="M26 33 H118"/><path d="M26 50 H118"/><path d="M26 66 H118"/>
</g>
<!-- groove lip highlight -->
<g stroke="#d8ab77" stroke-width="1.5" stroke-linecap="round" opacity="0.7">
 <path d="M28 36 H116"/><path d="M28 53 H116"/><path d="M28 69 H116"/>
</g>
{''.join(clods)}
{shimmer}
<!-- corner bolts -->
<g fill="#efd6a6" stroke="#5f4029" stroke-width="1">
 <circle cx="14" cy="16" r="2.2"/><circle cx="130" cy="16" r="2.2"/>
 <circle cx="14" cy="76" r="2.2"/><circle cx="130" cy="76" r="2.2"/>
</g>
"""
    save_svg("environment/soil/soil_plot.svg", svg(144, 96, bed(True)))
    save_svg("environment/soil/soil_plot_watered.svg", svg(144, 96, bed(False)))

    # untilled / freshly opened bed
    save_svg(
        "environment/soil/soil_plot_fresh.svg",
        svg(144, 96, f"""
<rect x="8" y="16" width="128" height="72" rx="10" fill="#2c422c" opacity="0.2"/>
<rect x="8" y="10" width="128" height="72" rx="9" fill="#9d8a63" stroke="#6a5c40" stroke-width="4"/>
<rect x="15" y="17" width="114" height="58" rx="5" fill="#8b7a58" stroke="#5f5238" stroke-width="2.4"/>
<g fill="#6e995d" opacity="0.9">
 <ellipse cx="34" cy="34" rx="9" ry="5"/><ellipse cx="60" cy="52" rx="8" ry="4.6"/><ellipse cx="96" cy="36" rx="10" ry="5.4"/><ellipse cx="112" cy="62" rx="7" ry="4"/>
</g>
<g stroke="#7a6a4a" stroke-width="2" stroke-linecap="round"><path d="M24 44 H50 M70 30 H96 M40 66 H70"/></g>
"""),
    )


def _noop3():
    return None


# ================================================================ CROPS
# Each crop gets its own silhouette in both the mature-plant stage and the
# harvested produce icon, so no two crops read as "the same object recoloured".

CROP_STYLE = {
    "carrot":     dict(kind="root",  leaf="#5f9a50", accent="#ee8942"),
    "tomato":     dict(kind="fruit", leaf="#4f8a4a", accent="#d94b45"),
    "potato":     dict(kind="root",  leaf="#5f9457", accent="#c1925a"),
    "strawberry": dict(kind="berry", leaf="#4f8a4a", accent="#d84e5d"),
    "sunflower":  dict(kind="flower", leaf="#4f8a4a", accent="#f0c33f"),
    "rose":       dict(kind="flower", leaf="#4f8a4a", accent="#df7088"),
    "watermelon": dict(kind="fruit", leaf="#4f8a4a", accent="#4f9a4f"),
    "pineapple":  dict(kind="fruit", leaf="#4f8a4a", accent="#e6c24a"),
    "grapes":     dict(kind="berry", leaf="#4f8a4a", accent="#7b5ea7"),
    "blueberry":  dict(kind="berry", leaf="#4f8a4a", accent="#4a6fa5"),
    "raspberry":  dict(kind="berry", leaf="#4f8a4a", accent="#c94f7c"),
    "banana":     dict(kind="fruit", leaf="#4f8a4a", accent="#f0d96a"),
    "mango":      dict(kind="fruit", leaf="#4f8a4a", accent="#f0a04b"),
    "apple":      dict(kind="fruit", leaf="#4f8a4a", accent="#d94f4f"),
    "orange":     dict(kind="fruit", leaf="#4f8a4a", accent="#e89a3c"),
    "lemon":      dict(kind="fruit", leaf="#4f8a4a", accent="#f2e06a"),
    "peach":      dict(kind="fruit", leaf="#4f8a4a", accent="#f0a8a0"),
    "cabbage":    dict(kind="leafy", leaf="#5f9450", accent="#7fae6b"),
    "lettuce":    dict(kind="leafy", leaf="#69a35a", accent="#9fd68a"),
    "eggplant":   dict(kind="fruit", leaf="#4f8a4a", accent="#6b4f8a"),
    "cucumber":   dict(kind="vine",  leaf="#4f8a4a", accent="#7fc97f"),
    "corn":       dict(kind="stalk", leaf="#4f8a4a", accent="#e8d46a"),
    "pumpkin":    dict(kind="vine",  leaf="#4f8a4a", accent="#e89a3c"),
    "onion":      dict(kind="root",  leaf="#5f9a50", accent="#d9c9a0"),
    "garlic":     dict(kind="root",  leaf="#5f9457", accent="#e8e0c8"),
    "bellpepper": dict(kind="fruit", leaf="#4f8a4a", accent="#d9574f"),
    "broccoli":   dict(kind="leafy", leaf="#4f9450", accent="#5fae5f"),
    "cauliflower":dict(kind="leafy", leaf="#5f9450", accent="#e8e4d8"),
    "radish":     dict(kind="root",  leaf="#5f9a50", accent="#d9576f"),
}

CROP_FOLDER = {
    "carrot": "carrots", "tomato": "tomatoes", "potato": "potatoes",
    "strawberry": "strawberries", "sunflower": "flowers", "rose": "flowers",
    "watermelon": "fruits", "pineapple": "fruits", "grapes": "fruits",
    "blueberry": "fruits", "raspberry": "fruits", "banana": "fruits",
    "mango": "fruits", "apple": "fruits", "orange": "fruits", "lemon": "fruits",
    "peach": "fruits", "cabbage": "vegetables", "lettuce": "vegetables",
    "eggplant": "vegetables", "cucumber": "vegetables", "corn": "vegetables",
    "pumpkin": "vegetables", "onion": "vegetables", "garlic": "vegetables",
    "bellpepper": "vegetables", "broccoli": "vegetables",
    "cauliflower": "vegetables", "radish": "vegetables",
}


def _plant_fruit(crop: str, leaf: str, accent: str) -> str:
    """Bush/vine plant with visible produce for the mature stage."""
    if crop == "tomato":
        return f"""
<path d="M48 82 V46" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<path d="M30 92 V58 M66 92 V62" stroke="#3f6b40" stroke-width="3" stroke-linecap="round"/>
<g fill="{leaf}" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 52 Q30 40 24 26 Q40 24 48 44 Z"/><path d="M48 52 Q66 40 72 26 Q56 24 48 44 Z"/>
 <path d="M34 66 Q20 60 14 48 Q28 46 36 58 Z"/><path d="M62 70 Q76 64 82 52 Q68 50 60 62 Z"/>
</g>
<g stroke="#3f6b40" stroke-width="2" fill="none" opacity="0.8"><path d="M48 78 q-10 6 -14 10"/><path d="M48 68 q12 6 16 12"/></g>
<g>
 <circle cx="36" cy="62" r="9" fill="{accent}" stroke="#9c3330" stroke-width="2.2"/>
 <circle cx="60" cy="52" r="8" fill="{accent}" stroke="#9c3330" stroke-width="2.2"/>
 <circle cx="52" cy="74" r="7.4" fill="#e8675f" stroke="#9c3330" stroke-width="2"/>
 <g fill="#5f8f47"><circle cx="36" cy="55" r="3.4"/><circle cx="60" cy="46" r="3.2"/></g>
 <circle cx="33" cy="59" r="2.2" fill="#fbb3a9" opacity="0.85"/>
</g>"""
    if crop in ("bellpepper", "eggplant"):
        col2 = "#8a5cb0" if crop == "eggplant" else "#e8715f"
        return f"""
<path d="M48 84 V44" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<g fill="{leaf}" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 50 Q28 42 22 26 Q40 26 48 44 Z"/><path d="M48 50 Q68 42 74 26 Q56 26 48 44 Z"/>
 <path d="M40 68 Q24 64 16 52 Q32 48 42 60 Z"/>
</g>
<path d="M54 46 q-9 -4 -12 4 q-3 18 4 26 q6 8 14 2 q8 -8 6 -20 q-2 -10 -12 -12 Z" fill="{accent}" stroke="#4f3a2a" stroke-width="2.2"/>
<path d="M54 46 q2 -6 6 -8" stroke="#4f6b3a" stroke-width="3" stroke-linecap="round"/>
<path d="M50 54 q-3 12 1 20" fill="none" stroke="{col2}" stroke-width="2.4" stroke-linecap="round" opacity="0.7"/>"""
    if crop == "cucumber":
        return f"""
<path d="M26 84 Q34 60 46 44 Q58 30 70 26" fill="none" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<g fill="{leaf}" stroke="#3a6336" stroke-width="2.2">
 <path d="M34 70 Q20 62 16 50 Q30 48 38 62 Z"/><path d="M46 52 Q34 40 34 28 Q48 30 50 44 Z"/>
 <path d="M62 40 Q52 28 54 16 Q66 20 66 34 Z"/>
</g>
<g fill="{accent}" stroke="#3f7a44" stroke-width="2.2">
 <ellipse cx="52" cy="58" rx="7" ry="14" transform="rotate(24 52 58)"/>
 <ellipse cx="66" cy="42" rx="6" ry="12" transform="rotate(30 66 42)"/>
</g>
<g stroke="#a9e0a0" stroke-width="1.4" opacity="0.8"><path d="M46 50 l4 6 M52 60 l4 6 M60 36 l4 6"/></g>"""
    if crop == "pumpkin":
        return f"""
<path d="M48 84 Q40 66 34 54" fill="none" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<g fill="{leaf}" stroke="#3a6336" stroke-width="2.2">
 <path d="M38 62 Q22 56 16 44 Q32 42 40 56 Z"/><path d="M50 56 Q64 46 68 34 Q54 34 48 48 Z"/>
</g>
<g>
 <ellipse cx="50" cy="72" rx="22" ry="15" fill="{accent}" stroke="#a4611f" stroke-width="2.6"/>
 <path d="M40 60 q-5 12 0 23 M50 58 v28 M60 60 q5 12 0 23" fill="none" stroke="#c97a28" stroke-width="2"/>
 <path d="M50 58 q2 -7 6 -9" stroke="#4f7a37" stroke-width="3.2" stroke-linecap="round"/>
</g>"""
    # generic hanging fruit bush
    return f"""
<path d="M48 84 V50" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<path d="M30 94 V66 M66 94 V70" stroke="#3f6b40" stroke-width="3" stroke-linecap="round"/>
<g fill="{leaf}" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 54 Q28 44 22 28 Q40 26 48 46 Z"/><path d="M48 54 Q68 44 74 28 Q56 26 48 46 Z"/>
 <path d="M36 70 Q20 64 14 50 Q30 48 38 62 Z"/><path d="M62 66 Q78 60 84 46 Q68 46 60 60 Z"/>
</g>
<g stroke="#3f6b40" stroke-width="2" fill="none" opacity="0.8"><path d="M48 66 q-12 6 -18 12"/><path d="M48 60 q10 6 14 12"/></g>
<g>
 <circle cx="34" cy="68" r="7.6" fill="{accent}" stroke="#4a3a28" stroke-width="2"/>
 <circle cx="54" cy="58" r="7" fill="{accent}" stroke="#4a3a28" stroke-width="2"/>
 <circle cx="64" cy="72" r="6.4" fill="{accent}" stroke="#4a3a28" stroke-width="2"/>
 <circle cx="31" cy="65" r="1.9" fill="#ffffff" opacity="0.6"/>
</g>"""


def _plant_berry(crop: str, accent: str) -> str:
    return f"""
<path d="M48 84 V52" stroke="#3f6b40" stroke-width="4" stroke-linecap="round"/>
<g fill="#4f8a4a" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 56 Q26 46 20 28 Q40 26 48 48 Z"/><path d="M48 56 Q70 46 76 28 Q56 26 48 48 Z"/>
 <path d="M34 70 Q18 66 12 52 Q28 48 38 62 Z"/><path d="M62 70 Q78 66 84 52 Q68 48 58 62 Z"/>
</g>
<g fill="{accent}" stroke="#3a2a35" stroke-width="1.6">
 <circle cx="32" cy="62" r="5.4"/><circle cx="38" cy="70" r="4.6"/><circle cx="54" cy="56" r="5.6"/>
 <circle cx="60" cy="66" r="5"/><circle cx="48" cy="70" r="4.8"/><circle cx="66" cy="58" r="4.4"/>
</g>
<g fill="#ffffff" opacity="0.55"><circle cx="30" cy="60" r="1.4"/><circle cx="52" cy="54" r="1.4"/><circle cx="58" cy="64" r="1.2"/></g>"""


def _plant_root(crop: str, accent: str) -> str:
    if crop == "carrot":
        return f"""
<g fill="#5f9a50" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 66 Q30 54 24 34 Q42 36 48 58 Z"/><path d="M48 66 Q66 54 72 34 Q54 36 48 58 Z"/>
 <path d="M48 66 Q40 40 44 20 Q54 36 48 66 Z"/>
</g>
<path d="M48 62 q-8 8 -3 22 q4 9 8 0 q4 -12 -5 -22 Z" fill="{accent}" stroke="#b4611e" stroke-width="2.2"/>
<path d="M44 72 h4 M46 78 h3" stroke="#b4611e" stroke-width="1.4" stroke-linecap="round"/>"""
    if crop in ("onion", "garlic"):
        return f"""
<g fill="#5f9a50" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M46 60 Q38 38 30 24 Q42 34 48 56 Z"/><path d="M50 60 Q58 38 66 24 Q54 34 48 56 Z"/>
 <path d="M48 60 Q46 36 48 22 Q50 36 48 60 Z"/>
</g>
<ellipse cx="48" cy="70" rx="14" ry="12" fill="{accent}" stroke="#9a8a60" stroke-width="2.4"/>
<path d="M40 66 q8 -6 16 0 M42 74 q6 -5 12 0" fill="none" stroke="#b7a77a" stroke-width="1.6"/>"""
    # radish / potato
    return f"""
<g fill="#5f9457" stroke="#3a6336" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 62 Q30 54 24 36 Q42 36 48 56 Z"/><path d="M48 62 Q66 54 72 36 Q54 36 48 56 Z"/>
 <path d="M48 62 Q44 38 48 22 Q52 38 48 62 Z"/>
</g>
<ellipse cx="48" cy="72" rx="16" ry="12" fill="{accent}" stroke="#8a6a3a" stroke-width="2.4"/>
<g fill="#c9a87a" opacity="0.8"><circle cx="40" cy="70" r="2"/><circle cx="54" cy="74" r="2.2"/><circle cx="48" cy="78" r="1.8"/></g>"""


def _plant_leafy(crop: str, accent: str) -> str:
    if crop == "cabbage":
        return f"""
<g fill="{accent}" stroke="#3f6b3a" stroke-width="2.4">
 <ellipse cx="48" cy="66" rx="26" ry="20"/>
 <path d="M48 50 Q34 54 30 72 Q44 76 48 62 Q52 76 66 72 Q62 54 48 50 Z" fill="#a8d08c"/>
 <path d="M48 54 Q40 62 40 76" fill="none" stroke="#5f9450" stroke-width="1.8"/>
</g>"""
    if crop == "lettuce":
        return f"""
<g fill="{accent}" stroke="#4f7c48" stroke-width="2.2" stroke-linejoin="round">
 <path d="M48 82 Q26 74 24 54 Q40 52 48 62 Z"/><path d="M48 82 Q70 74 72 54 Q56 52 48 62 Z"/>
 <path d="M48 84 Q34 62 40 40 Q48 46 48 62 Q48 46 56 40 Q62 62 48 84 Z"/>
 <path d="M48 84 Q22 66 20 46 Q36 50 48 64 Z"/>
</g>"""
    if crop == "broccoli":
        return f"""
<path d="M48 84 V62" stroke="#4f7c48" stroke-width="6" stroke-linecap="round"/>
<g fill="#4f9450" stroke="#3f6b3a" stroke-width="2.2">
 <path d="M30 74 Q20 64 26 54 Q38 56 40 66 Z"/><path d="M66 74 Q76 64 70 54 Q58 56 56 66 Z"/>
</g>
<g fill="{accent}" stroke="#3f6b3a" stroke-width="2.2">
 <circle cx="44" cy="46" r="14"/><circle cx="58" cy="50" r="11"/><circle cx="36" cy="54" r="10"/>
</g>
<g fill="#8ac47a" opacity="0.75"><circle cx="40" cy="40" r="3.6"/><circle cx="52" cy="44" r="3.2"/><circle cx="58" cy="52" r="2.8"/></g>"""
    if crop == "cauliflower":
        return f"""
<path d="M48 84 V64" stroke="#4f7c48" stroke-width="6" stroke-linecap="round"/>
<g fill="#5f9450" stroke="#3f6b3a" stroke-width="2.2">
 <path d="M28 78 Q16 70 22 56 Q36 58 38 68 Z"/><path d="M68 78 Q80 70 74 56 Q60 58 58 68 Z"/>
 <path d="M22 60 Q18 44 32 44 Q34 56 26 62 Z"/><path d="M74 60 Q78 44 64 44 Q62 56 70 62 Z"/>
</g>
<g fill="{accent}" stroke="#b7b19a" stroke-width="2.2">
 <circle cx="44" cy="52" r="13"/><circle cx="56" cy="56" r="11"/><circle cx="48" cy="64" r="10"/>
</g>
<g fill="#fbf7ea" opacity="0.8"><circle cx="40" cy="48" r="3.4"/><circle cx="52" cy="52" r="3"/></g>"""
    return _plant_leafy("lettuce", accent)


def _plant_flower(crop: str, accent: str) -> str:
    if crop == "sunflower":
        petals = "".join(
            f'<ellipse cx="{48 + math.cos(i*math.tau/12)*17:.1f}" cy="{40 + math.sin(i*math.tau/12)*17:.1f}" rx="6.4" ry="10" '
            f'transform="rotate({i*30} {48 + math.cos(i*math.tau/12)*17:.1f} {40 + math.sin(i*math.tau/12)*17:.1f})" '
            f'fill="{accent}" stroke="#b8862a" stroke-width="1.6"/>'
            for i in range(12)
        )
        return f"""
<path d="M48 86 V44" stroke="#4f7c48" stroke-width="5" stroke-linecap="round"/>
<g fill="#5f9a50" stroke="#3f6b3a" stroke-width="2">
 <path d="M48 72 Q28 68 22 54 Q40 52 48 64 Z"/><path d="M48 64 Q68 60 74 46 Q56 44 48 58 Z"/>
</g>
{petals}
<circle cx="48" cy="40" r="11" fill="#6b4a2a" stroke="#48301b" stroke-width="2"/>
<circle cx="44" cy="37" r="2.4" fill="#8a6338"/><circle cx="52" cy="43" r="2" fill="#8a6338"/>"""
    petals = "".join(
        f'<ellipse cx="{48 + math.cos(i*math.tau/6)*9:.1f}" cy="{36 + math.sin(i*math.tau/6)*9:.1f}" rx="7" ry="8.4" '
        f'fill="{accent}" stroke="#a04a5e" stroke-width="1.6"/>'
        for i in range(6)
    )
    return f"""
<path d="M48 86 V48" stroke="#4f7c48" stroke-width="4" stroke-linecap="round"/>
<g fill="#5f9a50" stroke="#3f6b3a" stroke-width="2">
 <path d="M48 76 Q30 70 26 58 Q42 56 48 68 Z"/><path d="M48 66 Q66 60 70 48 Q54 46 48 60 Z"/>
</g>
{petals}
<circle cx="48" cy="36" r="5.4" fill="#f6cf6a" stroke="#a8792a" stroke-width="1.4"/>"""


def _plant_stalk(crop: str, accent: str) -> str:
    return f"""
<path d="M48 88 V26" stroke="#4f7c48" stroke-width="5" stroke-linecap="round"/>
<g fill="#5f9a50" stroke="#3f6b3a" stroke-width="2" stroke-linejoin="round">
 <path d="M48 44 Q26 46 20 30 Q40 24 48 38 Z"/><path d="M48 56 Q70 58 76 42 Q56 36 48 50 Z"/>
 <path d="M48 70 Q28 72 24 58 Q42 52 48 64 Z"/>
</g>
<g>
 <ellipse cx="58" cy="52" rx="8" ry="14" fill="{accent}" stroke="#a89335" stroke-width="2"/>
 <path d="M54 40 q-4 12 0 24 M62 40 q4 12 0 24" fill="none" stroke="#c9b64a" stroke-width="1.6"/>
 <path d="M58 38 q-10 -6 -14 -12 M58 38 q10 -6 14 -12" fill="none" stroke="#8fbf6a" stroke-width="3" stroke-linecap="round"/>
</g>"""


def _produce(crop: str, accent: str) -> str:
    if crop == "carrot":
        return f"""
<path d="M34 30 q-8 -10 -4 -18 q8 2 8 14 Z" fill="#5f9a50" stroke="#3a6336" stroke-width="2"/>
<path d="M46 28 q-2 -14 6 -18 q6 8 -2 18 Z" fill="#6aa65a" stroke="#3a6336" stroke-width="2"/>
<path d="M40 26 q-2 -12 4 -16 q6 6 2 16 Z" fill="#74b463" stroke="#3a6336" stroke-width="2"/>
<path d="M34 34 q8 -6 20 -2 q-4 22 -12 34 q-6 -14 -8 -32 Z" fill="{accent}" stroke="#b4611e" stroke-width="3" stroke-linejoin="round"/>
<path d="M39 44 h6 M41 54 h5 M43 62 h4" stroke="#c26f24" stroke-width="2" stroke-linecap="round"/>"""
    if crop == "tomato":
        return f"""
<circle cx="48" cy="54" r="26" fill="{accent}" stroke="#9c3330" stroke-width="3.4"/>
<path d="M30 44 Q36 34 44 40" fill="none" stroke="#f9a08f" stroke-width="4" stroke-linecap="round" opacity="0.8"/>
<path d="M48 30 q-8 -8 -16 -4 q4 8 14 8 q-2 -10 4 -12 q4 6 3 12 q9 -5 15 1 q-6 8 -17 4 Z" fill="#5f8f47" stroke="#3f6b32" stroke-width="2.4" stroke-linejoin="round"/>"""
    if crop == "potato":
        return f"""
<ellipse cx="48" cy="54" rx="27" ry="20" fill="{accent}" stroke="#8a6238" stroke-width="3.4"/>
<g fill="#d3b07f" opacity="0.9"><circle cx="38" cy="48" r="2.6"/><circle cx="56" cy="58" r="2.4"/><circle cx="46" cy="64" r="2"/><circle cx="60" cy="46" r="1.8"/></g>"""
    if crop == "strawberry":
        return f"""
<path d="M48 32 Q28 34 30 52 Q34 74 48 82 Q62 74 66 52 Q68 34 48 32 Z" fill="{accent}" stroke="#9c2f3c" stroke-width="3.2" stroke-linejoin="round"/>
<g fill="#f6e08a"><circle cx="40" cy="46" r="1.8"/><circle cx="54" cy="48" r="1.8"/><circle cx="46" cy="58" r="1.8"/><circle cx="58" cy="62" r="1.8"/><circle cx="48" cy="70" r="1.6"/></g>
<path d="M48 32 q-12 -10 -20 -4 q8 10 20 6 q12 4 20 -4 q-8 -8 -20 2 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="2.2"/>"""
    if crop == "sunflower":
        petals = "".join(
            f'<ellipse cx="{48 + math.cos(i*math.tau/12)*22:.1f}" cy="{46 + math.sin(i*math.tau/12)*22:.1f}" rx="8" ry="13" '
            f'transform="rotate({i*30} {48 + math.cos(i*math.tau/12)*22:.1f} {46 + math.sin(i*math.tau/12)*22:.1f})" '
            f'fill="{accent}" stroke="#b8862a" stroke-width="2"/>'
            for i in range(12)
        )
        return petals + """
<circle cx="48" cy="46" r="15" fill="#6b4a2a" stroke="#48301b" stroke-width="2.6"/>
<g fill="#8a6338"><circle cx="43" cy="42" r="2.6"/><circle cx="53" cy="50" r="2.4"/><circle cx="48" cy="38" r="2"/></g>"""
    if crop == "rose":
        return f"""
<circle cx="48" cy="50" r="24" fill="{accent}" stroke="#a04a5e" stroke-width="3"/>
<path d="M48 50 m-4 0 a4 4 0 1 1 8 0 a7 7 0 1 1 -14 0 a10 10 0 1 1 20 0 a13 13 0 1 1 -26 0" fill="none" stroke="#fbe1e8" stroke-width="2.6"/>
<path d="M48 74 V40" stroke="#3f6b32" stroke-width="0"/>
<path d="M60 70 Q72 64 76 52 Q64 52 58 62 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="2"/>"""
    if crop == "watermelon":
        return f"""
<circle cx="48" cy="54" r="28" fill="{accent}" stroke="#2f6b33" stroke-width="3.4"/>
<g stroke="#3f8442" stroke-width="3" fill="none"><path d="M31 38 q10 16 0 34"/><path d="M48 30 q6 24 0 48"/><path d="M65 38 q-10 16 0 34"/></g>"""
    if crop == "pineapple":
        return f"""
<g fill="#5f9450" stroke="#3f6b32" stroke-width="2">
 <path d="M48 36 q-6 -22 -16 -28 q2 18 10 30 Z"/><path d="M48 36 q6 -22 16 -28 q-2 18 -10 30 Z"/><path d="M48 36 q0 -24 0 -30 q6 14 4 30 Z"/>
</g>
<path d="M32 40 q16 -10 32 0 q-2 26 -16 40 q-14 -14 -16 -40 Z" fill="{accent}" stroke="#a8892a" stroke-width="3"/>
<g stroke="#b8963a" stroke-width="1.6"><path d="M36 50 l24 8 M36 60 l22 8 M40 44 l20 6"/></g>"""
    if crop == "grapes":
        circles = "".join(
            f'<circle cx="{48 + dx}" cy="{36 + dy}" r="7.4" fill="{accent}" stroke="#4f3a72" stroke-width="1.8"/>'
            for dx, dy in [(-10, 4), (0, 0), (10, 4), (-5, 14), (5, 14), (0, 24)]
        )
        return f'<path d="M48 26 q4 -8 10 -10" stroke="#4f7c48" stroke-width="3" stroke-linecap="round" fill="none"/>{circles}<path d="M56 22 q10 -6 16 2 q-10 6 -16 -2 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="1.8"/>'
    if crop == "blueberry":
        circles = "".join(
            f'<circle cx="{48 + dx}" cy="{42 + dy}" r="8" fill="{accent}" stroke="#2f4a72" stroke-width="1.8"/>'
            f'<path d="M{44 + dx} {38 + dy} l8 0" stroke="#7f9cc9" stroke-width="1.4"/>'
            for dx, dy in [(-11, 4), (2, -2), (13, 6), (-4, 16)]
        )
        return circles
    if crop == "raspberry":
        dots = "".join(
            f'<circle cx="{48 + dx}" cy="{50 + dy}" r="5.4" fill="{accent}" stroke="#8f3456" stroke-width="1.4"/>'
            for dx, dy in [(-9, -6), (0, -8), (9, -6), (-13, 4), (-4, 2), (5, 2), (13, 4), (-9, 12), (0, 12), (9, 12), (0, 20)]
        )
        return f'<path d="M48 34 q-8 -8 -14 -6 q4 8 12 8 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="1.8"/>{dots}'
    if crop == "banana":
        return f"""
<path d="M26 34 q6 40 44 40 q-6 -12 -18 -16 q-20 -6 -18 -24 Z" fill="{accent}" stroke="#b8a034" stroke-width="3" stroke-linejoin="round"/>
<path d="M30 38 q6 30 36 34" fill="none" stroke="#fdf3b6" stroke-width="3" opacity="0.8"/>
<path d="M24 30 q2 -6 6 -4" stroke="#6b5a25" stroke-width="3" stroke-linecap="round"/>"""
    if crop == "mango":
        return f"""
<path d="M34 66 q-12 -18 2 -32 q12 -12 24 -2 q12 10 2 24 q-10 16 -28 10 Z" fill="{accent}" stroke="#b46a22" stroke-width="3"/>
<path d="M44 38 q4 -8 10 -8" stroke="#6b5a25" stroke-width="3" stroke-linecap="round" fill="none"/>
<path d="M40 50 q10 -6 18 -2" fill="none" stroke="#f9c98a" stroke-width="3.4" stroke-linecap="round" opacity="0.8"/>"""
    if crop == "apple":
        return f"""
<path d="M48 32 q-22 -4 -24 18 q-2 22 24 30 q26 -8 24 -30 q-2 -22 -24 -18 Z" fill="{accent}" stroke="#9c3330" stroke-width="3.4"/>
<path d="M48 32 q2 -10 6 -12" stroke="#6b4a2a" stroke-width="3.4" stroke-linecap="round" fill="none"/>
<path d="M56 24 q10 -8 18 -2 q-8 8 -18 2 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="2"/>
<path d="M36 46 q4 -6 10 -4" fill="none" stroke="#f6b0a4" stroke-width="3.6" stroke-linecap="round" opacity="0.85"/>"""
    if crop == "orange":
        return f"""
<circle cx="48" cy="54" r="26" fill="{accent}" stroke="#b46a1e" stroke-width="3.4"/>
<g fill="#c9791f" opacity="0.55"><circle cx="40" cy="46" r="1.6"/><circle cx="56" cy="52" r="1.6"/><circle cx="46" cy="62" r="1.6"/><circle cx="54" cy="40" r="1.4"/></g>
<path d="M48 28 q4 -8 10 -10" stroke="#4f7c48" stroke-width="3" stroke-linecap="round" fill="none"/>
<path d="M32 42 q6 -10 14 -10" fill="none" stroke="#ffd79a" stroke-width="4" stroke-linecap="round" opacity="0.8"/>"""
    if crop == "lemon":
        return f"""
<path d="M48 28 q22 0 24 26 q-2 26 -24 28 q-22 -2 -24 -28 q0 -26 24 -26 Z" fill="{accent}" stroke="#b8a034" stroke-width="3.2"/>
<path d="M48 28 q-4 -8 0 -10 q4 2 0 10" fill="{accent}" stroke="#b8a034" stroke-width="2"/>
<path d="M34 44 q6 -8 12 -8" fill="none" stroke="#fff7ba" stroke-width="4" stroke-linecap="round" opacity="0.85"/>"""
    if crop == "peach":
        return f"""
<circle cx="48" cy="54" r="25" fill="{accent}" stroke="#c4786e" stroke-width="3.2"/>
<path d="M50 30 q8 24 0 48" fill="none" stroke="#e08c82" stroke-width="2.6"/>
<path d="M48 30 q2 -8 8 -10" stroke="#4f7c48" stroke-width="3" stroke-linecap="round" fill="none"/>
<path d="M34 44 q6 -9 13 -9" fill="none" stroke="#ffd6cf" stroke-width="4" stroke-linecap="round" opacity="0.85"/>"""
    if crop == "cabbage":
        return f"""
<circle cx="48" cy="54" r="27" fill="{accent}" stroke="#4f7c48" stroke-width="3.2"/>
<path d="M48 32 Q32 38 30 58 Q44 64 48 48 Q52 64 66 58 Q64 38 48 32 Z" fill="#a8d08c" stroke="#4f7c48" stroke-width="2"/>
<path d="M48 36 Q40 48 42 76 M48 36 Q56 48 54 76" fill="none" stroke="#5f9450" stroke-width="2"/>"""
    if crop == "lettuce":
        return f"""
<g fill="{accent}" stroke="#4f7c48" stroke-width="2.4" stroke-linejoin="round">
 <path d="M48 82 Q22 72 20 48 Q38 46 48 60 Z"/><path d="M48 82 Q74 72 76 48 Q58 46 48 60 Z"/>
 <path d="M48 84 Q32 60 40 32 Q48 40 48 62 Q48 40 56 32 Q64 60 48 84 Z"/>
</g>"""
    if crop == "eggplant":
        return f"""
<path d="M44 30 q-16 6 -16 28 q0 24 20 24 q20 0 20 -24 q0 -20 -14 -26 Z" fill="{accent}" stroke="#4a3a68" stroke-width="3.2"/>
<path d="M44 30 q4 -8 10 -8" stroke="#4f7c48" stroke-width="3.4" stroke-linecap="round" fill="none"/>
<path d="M46 30 q-10 4 -12 16" fill="none" stroke="#a98fd0" stroke-width="4" stroke-linecap="round" opacity="0.8"/>
<path d="M36 40 q6 -4 10 -4" fill="none" stroke="#7a5f9f" stroke-width="2" stroke-linecap="round"/>"""
    if crop == "cucumber":
        return f"""
<ellipse cx="48" cy="52" rx="17" ry="30" transform="rotate(18 48 52)" fill="{accent}" stroke="#3f7a44" stroke-width="3.2"/>
<g fill="#5f9a50"><circle cx="40" cy="44" r="1.8"/><circle cx="54" cy="50" r="1.8"/><circle cx="44" cy="62" r="1.6"/></g>
<path d="M40 30 q-2 20 4 40" fill="none" stroke="#b7e8a8" stroke-width="3.4" stroke-linecap="round" opacity="0.8"/>"""
    if crop == "corn":
        return f"""
<path d="M48 84 q-4 -30 0 -50" stroke="#4f7c48" stroke-width="3"/>
<path d="M46 44 q-4 20 2 40 q8 -8 8 -22 q0 -14 -10 -18 Z" fill="{accent}" stroke="#a89335" stroke-width="3"/>
<g stroke="#c9b64a" stroke-width="1.6"><path d="M48 48 v34 M52 50 v28"/></g>
<path d="M50 78 q18 -10 22 -30 q-20 2 -26 20 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="2"/>
<path d="M46 78 q-18 -10 -22 -30 q20 2 26 20 Z" fill="#5f9450" stroke="#3f6b32" stroke-width="2"/>"""
    if crop == "pumpkin":
        return f"""
<ellipse cx="48" cy="58" rx="28" ry="22" fill="{accent}" stroke="#a4611f" stroke-width="3.2"/>
<path d="M38 40 q-6 18 0 36 M48 36 v44 M58 40 q6 18 0 36" fill="none" stroke="#c97a28" stroke-width="2.2"/>
<path d="M48 36 q2 -10 8 -12" stroke="#4f7a37" stroke-width="3.6" stroke-linecap="round" fill="none"/>"""
    if crop == "onion":
        return f"""
<path d="M48 28 q-2 -10 0 -14 M48 28 q-8 -8 -12 -8 M48 28 q8 -8 12 -8" fill="none" stroke="#5f9a50" stroke-width="2.6" stroke-linecap="round"/>
<ellipse cx="48" cy="58" rx="24" ry="22" fill="{accent}" stroke="#a89060" stroke-width="3.2"/>
<path d="M30 52 q18 -8 36 0 M32 64 q16 -6 32 0" fill="none" stroke="#b7a77a" stroke-width="2"/>"""
    if crop == "garlic":
        return f"""
<path d="M48 26 q-4 -10 0 -12 q4 2 0 12" stroke="#c9c2a8" stroke-width="2.6" fill="none"/>
<path d="M48 30 q-22 4 -22 22 q0 24 22 28 q22 -4 22 -28 q0 -18 -22 -22 Z" fill="{accent}" stroke="#b7b19a" stroke-width="3"/>
<path d="M40 40 q-2 22 8 38 M56 40 q2 22 -8 38" fill="none" stroke="#d8d2bc" stroke-width="2.2"/>"""
    if crop == "bellpepper":
        return f"""
<path d="M42 30 q-16 4 -16 22 q0 22 22 26 q22 -4 22 -26 q0 -18 -16 -22 q-6 6 -12 0 Z" fill="{accent}" stroke="#a03a33" stroke-width="3.2"/>
<path d="M48 30 q2 -8 8 -10" stroke="#4f7c48" stroke-width="3.4" stroke-linecap="round" fill="none"/>
<path d="M40 40 q-6 12 -2 26" fill="none" stroke="#f28b7c" stroke-width="4" stroke-linecap="round" opacity="0.8"/>"""
    if crop == "broccoli":
        return f"""
<path d="M48 84 V56" stroke="#4f7c48" stroke-width="8" stroke-linecap="round"/>
<g fill="{accent}" stroke="#3f6b3a" stroke-width="3">
 <circle cx="44" cy="42" r="17"/><circle cx="61" cy="48" r="13"/><circle cx="30" cy="50" r="12"/>
</g>
<g fill="#8ac47a" opacity="0.75"><circle cx="40" cy="36" r="4"/><circle cx="58" cy="44" r="3.4"/><circle cx="30" cy="46" r="3"/></g>"""
    if crop == "cauliflower":
        return f"""
<g fill="#5f9450" stroke="#3f6b3a" stroke-width="2.4">
 <path d="M20 74 Q6 66 12 50 Q28 52 30 64 Z"/><path d="M76 74 Q90 66 84 50 Q68 52 66 64 Z"/>
</g>
<g fill="{accent}" stroke="#b7b19a" stroke-width="3">
 <circle cx="44" cy="46" r="18"/><circle cx="61" cy="52" r="14"/><circle cx="30" cy="54" r="13"/>
</g>
<g fill="#fbf7ea" opacity="0.8"><circle cx="38" cy="40" r="4"/><circle cx="56" cy="48" r="3.4"/></g>"""
    if crop == "radish":
        return f"""
<path d="M40 26 q-4 -10 0 -14 M48 24 q0 -12 0 -16 M56 26 q4 -10 0 -14" fill="none" stroke="#5f9a50" stroke-width="2.6" stroke-linecap="round"/>
<path d="M48 28 q20 0 22 20 q0 22 -22 30 q-22 -8 -22 -30 q2 -20 22 -20 Z" fill="{accent}" stroke="#9c2f3c" stroke-width="3.2"/>
<path d="M48 78 v6" stroke="#f2d8dc" stroke-width="3" stroke-linecap="round"/>
<path d="M36 44 q6 -8 12 -8" fill="none" stroke="#f6a8b4" stroke-width="4" stroke-linecap="round" opacity="0.8"/>"""
    return f'<circle cx="48" cy="54" r="24" fill="{accent}" stroke="#4a3a28" stroke-width="3"/>'


def _seed_packet(crop: str, accent: str, emblem: str) -> str:
    # Fit the 96x96 produce emblem into the 34x32 label window. A plain
    # translate+scale group is used (no clipPath) so every renderer, including
    # ThorVG, draws it identically.
    scale = 32.0 / 96.0
    tx = 40.0 - 48.0 * scale
    ty = 45.0 - 48.0 * scale
    return f"""
<rect x="14" y="8" width="52" height="64" rx="7" fill="#faefd6" stroke="#7a5a3c" stroke-width="3.2"/>
<rect x="14" y="8" width="52" height="15" rx="6" fill="{accent}" stroke="#7a5a3c" stroke-width="2.8"/>
<path d="M22 12 h18" stroke="#fff6e2" stroke-width="2.4" stroke-linecap="round" opacity="0.7"/>
<circle cx="26" cy="15" r="1.8" fill="#fff8e6"/><circle cx="54" cy="15" r="1.8" fill="#fff8e6"/>
<rect x="21" y="27" width="38" height="36" rx="4" fill="#fffaf0" stroke="#d9c8a4" stroke-width="1.4"/>
<g transform="translate({tx:.2f},{ty:.2f}) scale({scale:.4f})">{emblem}</g>
<rect x="21" y="27" width="38" height="36" rx="4" fill="none" stroke="#d9c8a4" stroke-width="1.4"/>
"""


def generate_crops() -> None:
    # ---- growth stages (shared early frames, per-crop mature frame)
    save_svg(
        "crops/stages/stage_1_seed.svg",
        svg(96, 96, f"""
<ellipse cx="48" cy="74" rx="26" ry="8" fill="#4a3222" opacity="0.35"/>
<g fill="#6b4a30" stroke="#432c1e" stroke-width="1.6">
 <ellipse cx="34" cy="72" rx="9" ry="4.6"/><ellipse cx="62" cy="71" rx="9" ry="4.6"/><ellipse cx="48" cy="78" rx="10" ry="5"/>
</g>
<g fill="#e8cf9a" stroke="#8c6c3b" stroke-width="1.4">
 <ellipse cx="34" cy="70" rx="3.4" ry="2.1"/><ellipse cx="62" cy="69" rx="3.2" ry="2"/><ellipse cx="48" cy="76" rx="3.8" ry="2.3"/>
</g>"""),
    )
    save_svg(
        "crops/stages/stage_2_sprout.svg",
        svg(96, 96, f"""
<ellipse cx="48" cy="80" rx="24" ry="7" fill="#4a3222" opacity="0.3"/>
<g stroke="#4f7c48" stroke-width="3" stroke-linecap="round" fill="none">
 <path d="M38 78 V64"/><path d="M58 78 V66"/>
</g>
<g fill="#8bca6d" stroke="#4f7c48" stroke-width="2.2">
 <ellipse cx="31" cy="62" rx="8" ry="4.6" transform="rotate(-24 31 62)"/>
 <ellipse cx="45" cy="62" rx="8" ry="4.6" transform="rotate(24 45 62)"/>
 <ellipse cx="51" cy="64" rx="7.4" ry="4.4" transform="rotate(-24 51 64)"/>
 <ellipse cx="64" cy="64" rx="7.4" ry="4.4" transform="rotate(24 64 64)"/>
</g>"""),
    )
    save_svg(
        "crops/stages/stage_3_growing.svg",
        svg(96, 96, f"""
<ellipse cx="48" cy="84" rx="30" ry="8" fill="#4a3222" opacity="0.3"/>
<g fill="#5e9a50" stroke="#3c6638" stroke-width="2.8" stroke-linejoin="round">
 <path d="M48 84 Q30 62 22 46 Q40 44 48 64 Z"/>
 <path d="M48 84 Q66 62 74 46 Q56 44 48 64 Z"/>
 <path d="M48 84 Q38 54 46 30 Q56 54 48 84 Z"/>
</g>
<path d="M48 86 V38" stroke="#3c6638" stroke-width="2.4" stroke-linecap="round"/>
<g fill="#a3d68a"><circle cx="38" cy="56" r="3.6"/><circle cx="58" cy="54" r="3.4"/></g>"""),
    )
    save_svg(
        "crops/stages/stage_4_mature_veg.svg",
        svg(96, 96, f"""
<ellipse cx="48" cy="88" rx="32" ry="8" fill="#4a3222" opacity="0.3"/>
<g fill="#549048" stroke="#355e32" stroke-width="2.8" stroke-linejoin="round">
 <path d="M48 86 Q26 66 18 46 Q38 44 48 66 Z"/>
 <path d="M48 86 Q70 66 78 46 Q58 44 48 66 Z"/>
 <path d="M48 86 Q34 54 42 30 Q56 46 48 86 Z"/>
 <path d="M48 86 Q62 54 54 30 Q42 46 48 86 Z"/>
</g>
<g fill="#9cd37c"><circle cx="38" cy="58" r="4.4"/><circle cx="58" cy="56" r="4"/></g>
<circle cx="34" cy="34" r="6" fill="#f6d36a" stroke="#b8862a" stroke-width="1.8"/>
<circle cx="64" cy="38" r="5" fill="#f6d36a" stroke="#b8862a" stroke-width="1.6"/>"""),
    )

    # per-crop mature plant + produce + seed packet
    for crop, style in CROP_STYLE.items():
        leaf = style["leaf"]
        accent = style["accent"]
        kind = style["kind"]
        if kind == "flower":
            plant = _plant_flower(crop, accent)
            produce = _produce(crop, accent)
        elif kind == "berry":
            plant = _plant_berry(crop, accent)
            produce = _produce(crop, accent)
        elif kind == "root":
            plant = _plant_root(crop, accent)
            produce = _produce(crop, accent)
        elif kind == "leafy":
            plant = _plant_leafy(crop, accent)
            produce = _produce(crop, accent)
        elif kind == "stalk":
            plant = _plant_stalk(crop, accent)
            produce = _produce(crop, accent)
        else:
            plant = _plant_fruit(crop, leaf, accent)
            produce = _produce(crop, accent)

        mature_body = (
            '<ellipse cx="48" cy="88" rx="32" ry="8" fill="#4a3222" opacity="0.3"/>\n' + plant
        )
        save_svg(f"crops/stages/{crop}_stage_4.svg", svg(96, 96, mature_body))

        folder = CROP_FOLDER[crop]
        save_svg(f"crops/{folder}/{crop}.svg", svg(96, 96, produce))
        save_svg(f"crops/seeds/{crop}_seed.svg", svg(80, 80, _seed_packet(crop, accent, produce)))


# ================================================================ FLOWERS (decorative)
def generate_flowers() -> None:
    flower_colors = [
        ("daisy", "#fffdf2", "#f3c33f"),
        ("tulip", "#f08aa4", "#ffe9ef"),
        ("lavender", "#b7a4dd", "#e6ddf7"),
        ("poppy", "#e8604f", "#2f2a25"),
        ("bluebell", "#7fa8e6", "#d8e6fb"),
    ]
    for name, petal, accent in flower_colors:
        body = f"""
<path d="M30 82 V44" stroke="#5f9450" stroke-width="4" stroke-linecap="round"/>
<path d="M30 62 Q14 56 10 44 Q26 44 32 56 Z" fill="#6baa58" stroke="#3f6b32" stroke-width="2"/>
<g>
 <circle cx="30" cy="34" r="9" fill="{petal}" stroke="#c9a9a9" stroke-width="1.6"/>
 <circle cx="19" cy="42" r="9" fill="{petal}" stroke="#c9a9a9" stroke-width="1.6"/>
 <circle cx="41" cy="42" r="9" fill="{petal}" stroke="#c9a9a9" stroke-width="1.6"/>
 <circle cx="22" cy="25" r="8" fill="{petal}" stroke="#c9a9a9" stroke-width="1.6"/>
 <circle cx="38" cy="25" r="8" fill="{petal}" stroke="#c9a9a9" stroke-width="1.6"/>
 <circle cx="30" cy="33" r="6.4" fill="{accent}"/>
</g>"""
        save_svg(f"environment/flowers/{name}.svg", svg(60, 88, body))


def _noop2():
    return None


# ================================================================ INTERIORS
def generate_interiors() -> None:
    """Cozy, readable furniture with consistent 3/4 perspective, warm wood
    tones, fabric accents and soft contact shadows."""

    def wrap(w, h, body):
        return svg(w, h, body)

    # ---- BED -------------------------------------------------------
    save_svg("environment/interiors/bed.svg", wrap(110, 150, f"""
<ellipse cx="55" cy="140" rx="46" ry="8" fill="#3b2a1f" opacity="0.22"/>
<!-- frame -->
<rect x="8" y="14" width="94" height="126" rx="10" fill="{WOOD_DARK}" stroke="#4a3120" stroke-width="4"/>
<!-- headboard -->
<path d="M14 12 H96 Q102 12 102 20 V40 H8 V20 Q8 12 14 12 Z" fill="{WOOD}" stroke="#4a3120" stroke-width="3.4"/>
<g stroke="#8a5f3c" stroke-width="2" opacity="0.6"><path d="M24 20 v16 M42 20 v16 M60 20 v16 M78 20 v16"/></g>
<!-- mattress + duvet -->
<rect x="14" y="40" width="82" height="92" rx="8" fill="#f7efdc" stroke="#c4b69b" stroke-width="2.6"/>
<path d="M14 74 H96 V124 Q96 132 88 132 H22 Q14 132 14 124 Z" fill="#6f9d7d" stroke="#456b52" stroke-width="3"/>
<path d="M18 84 Q55 90 92 84" fill="none" stroke="#a6cbb0" stroke-width="4" stroke-linecap="round"/>
<path d="M18 104 Q55 110 92 104" fill="none" stroke="#4f7a5e" stroke-width="2.4" stroke-linecap="round" opacity="0.7"/>
<!-- pillows -->
<path d="M22 46 Q42 40 56 48 Q58 62 44 66 Q26 64 22 46 Z" fill="#fdf7e8" stroke="#c4b69b" stroke-width="2.4"/>
<path d="M56 46 Q74 40 86 48 Q86 62 72 66 Q58 62 56 46 Z" fill="#fbf2df" stroke="#c4b69b" stroke-width="2.4"/>
"""))

    # ---- RUG -------------------------------------------------------
    save_svg("environment/interiors/rug.svg", wrap(200, 130, f"""
<rect x="6" y="6" width="188" height="118" rx="16" fill="#c9885f" stroke="#8f5a3a" stroke-width="4"/>
<rect x="18" y="18" width="164" height="94" rx="10" fill="#e5bd93" stroke="#b9825b" stroke-width="3"/>
<g stroke="#c9885f" stroke-width="2.4" opacity="0.75">
 <path d="M34 30 H166 M34 100 H166"/>
</g>
<g fill="#a8694a" opacity="0.55">
 <circle cx="60" cy="65" r="5"/><circle cx="100" cy="65" r="5"/><circle cx="140" cy="65" r="5"/>
</g>
<g fill="#f2d8b6" opacity="0.8">
 <circle cx="80" cy="52" r="3"/><circle cx="120" cy="52" r="3"/><circle cx="80" cy="78" r="3"/><circle cx="120" cy="78" r="3"/>
</g>
"""))

    # ---- SOFA ------------------------------------------------------
    save_svg("environment/interiors/sofa.svg", wrap(140, 84, f"""
<ellipse cx="70" cy="76" rx="58" ry="7" fill="#3b2a1f" opacity="0.2"/>
<rect x="10" y="20" width="120" height="34" rx="12" fill="#8fa78f" stroke="#5a6f5a" stroke-width="3.2"/>
<rect x="6" y="40" width="128" height="30" rx="10" fill="#a3b8a1" stroke="#5a6f5a" stroke-width="3.2"/>
<rect x="10" y="38" width="52" height="24" rx="8" fill="#b5c8b2" stroke="#6f846f" stroke-width="2"/>
<rect x="78" y="38" width="52" height="24" rx="8" fill="#b5c8b2" stroke="#6f846f" stroke-width="2"/>
<rect x="4" y="32" width="14" height="40" rx="6" fill="#8fa78f" stroke="#5a6f5a" stroke-width="3"/>
<rect x="122" y="32" width="14" height="40" rx="6" fill="#8fa78f" stroke="#5a6f5a" stroke-width="3"/>
<g fill="{WOOD_DARK}"><rect x="18" y="68" width="8" height="10" rx="2"/><rect x="114" y="68" width="8" height="10" rx="2"/></g>
"""))

    # ---- TABLE -----------------------------------------------------
    save_svg("environment/interiors/table_wood.svg", wrap(110, 74, f"""
<ellipse cx="55" cy="68" rx="46" ry="6" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="16" width="94" height="22" rx="8" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<g stroke="#9a6c40" stroke-width="1.6" opacity="0.7"><path d="M22 18 v18 M44 18 v18 M66 18 v18 M88 18 v18"/></g>
<g fill="{WOOD_DARK}">
 <rect x="18" y="38" width="9" height="30" rx="3"/><rect x="83" y="38" width="9" height="30" rx="3"/>
</g>
<!-- small vase + cup for life -->
<path d="M52 8 h12 l-2 10 h-8 Z" fill="#c9885f" stroke="#8f5a3a" stroke-width="2"/>
<g fill="#e8797e"><circle cx="55" cy="4" r="3.4"/><circle cx="61" cy="3" r="3.4"/><circle cx="58" cy="0" r="3.4"/></g>
<ellipse cx="76" cy="12" rx="7" ry="4" fill="#f6efdd" stroke="#b9ab90" stroke-width="2"/>
"""))

    # ---- BOOKSHELF -------------------------------------------------
    save_svg("environment/interiors/bookshelf.svg", wrap(110, 130, f"""
<ellipse cx="55" cy="124" rx="44" ry="6" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="8" width="94" height="114" rx="6" fill="{WOOD_DARK}" stroke="#4a3120" stroke-width="3.4"/>
<rect x="14" y="14" width="82" height="102" rx="4" fill="#8a5f3c"/>
<g fill="{WOOD_LIGHT}" stroke="#4a3120" stroke-width="2"><rect x="14" y="46" width="82" height="6"/><rect x="14" y="80" width="82" height="6"/></g>
<g>
 <rect x="20" y="22" width="9" height="22" fill="#c96a5a" stroke="#8f4538" stroke-width="1.4"/>
 <rect x="31" y="24" width="8" height="20" fill="#6f9d7d" stroke="#456b52" stroke-width="1.4"/>
 <rect x="41" y="21" width="10" height="23" fill="#e2b873" stroke="#a07c3c" stroke-width="1.4"/>
 <rect x="53" y="25" width="8" height="19" fill="#7c8fb8" stroke="#4f5f80" stroke-width="1.4"/>
 <rect x="63" y="22" width="9" height="22" fill="#b98aa8" stroke="#7d5470" stroke-width="1.4"/>
 <rect x="20" y="56" width="10" height="20" fill="#e2b873" stroke="#a07c3c" stroke-width="1.4"/>
 <rect x="32" y="58" width="8" height="18" fill="#c96a5a" stroke="#8f4538" stroke-width="1.4"/>
 <rect x="42" y="55" width="9" height="21" fill="#7c8fb8" stroke="#4f5f80" stroke-width="1.4"/>
 <rect x="20" y="90" width="26" height="20" rx="3" fill="#c0a37a" stroke="#8a6f4a" stroke-width="1.8"/>
</g>
<path d="M52 90 h26 v20 h-26 Z" fill="#9c7a4f" stroke="#6d5136" stroke-width="1.8"/>
"""))

    # ---- CHEST -----------------------------------------------------
    save_svg("environment/interiors/chest.svg", wrap(96, 74, f"""
<ellipse cx="48" cy="68" rx="38" ry="6" fill="#3b2a1f" opacity="0.22"/>
<path d="M12 30 Q12 12 48 12 Q84 12 84 30 V60 Q84 66 78 66 H18 Q12 66 12 60 Z" fill="{WOOD}" stroke="#4a3120" stroke-width="3.2"/>
<path d="M12 32 H84 V44 H12 Z" fill="{WOOD_LIGHT}" stroke="#4a3120" stroke-width="2.6"/>
<g fill="#8a5f3c" stroke="#4a3120" stroke-width="2"><rect x="20" y="30" width="8" height="38" rx="2"/><rect x="68" y="30" width="8" height="38" rx="2"/></g>
<rect x="40" y="40" width="16" height="14" rx="3" fill="#e2c26a" stroke="#8a6a2b" stroke-width="2"/>
<circle cx="48" cy="47" r="2.4" fill="#6b5320"/>
"""))

    # ---- WARDROBE --------------------------------------------------
    save_svg("environment/interiors/wardrobe.svg", wrap(96, 140, f"""
<ellipse cx="48" cy="134" rx="38" ry="6" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="8" width="80" height="124" rx="6" fill="{WOOD}" stroke="#4a3120" stroke-width="3.4"/>
<path d="M10 12 H86 Q88 12 88 16 V128 H8 V16 Q8 12 10 12 Z" fill="{WOOD_LIGHT}" stroke="#4a3120" stroke-width="2.6"/>
<path d="M48 14 V130" stroke="#4a3120" stroke-width="3"/>
<g fill="#8a5f3c"><rect x="20" y="24" width="20" height="86" rx="3"/><rect x="56" y="24" width="20" height="86" rx="3"/></g>
<g fill="#e2c26a" stroke="#8a6a2b" stroke-width="1.6"><circle cx="43" cy="66" r="3.4"/><circle cx="53" cy="66" r="3.4"/></g>
<path d="M12 8 H84 Q88 8 90 12 L88 20 H8 L6 12 Q8 8 12 8 Z" fill="{WOOD_DARK}" stroke="#4a3120" stroke-width="2.6"/>
"""))

    # ---- FIREPLACE -------------------------------------------------
    save_svg("environment/interiors/fireplace.svg", wrap(140, 110, f"""
<ellipse cx="70" cy="104" rx="56" ry="7" fill="#3b2a1f" opacity="0.22"/>
<rect x="10" y="10" width="120" height="88" rx="8" fill="#b0a693" stroke="#5f5749" stroke-width="3.4"/>
<g stroke="#8d8471" stroke-width="1.6" opacity="0.7"><path d="M10 32 H130 M10 54 H130 M10 76 H130 M38 10 V32 M70 10 V32 M102 10 V32 M38 32 V54 M70 32 V54 M102 32 V54"/></g>
<path d="M40 96 V56 Q70 40 100 56 V96 Z" fill="#3a2a22" stroke="#241812" stroke-width="3"/>
<g>
 <path d="M56 96 Q60 74 70 66 Q80 74 84 96 Z" fill="#f08a3c" opacity="0.95"/>
 <path d="M62 96 Q66 82 70 78 Q74 82 78 96 Z" fill="#ffd070"/>
</g>
<rect x="6" y="96" width="128" height="10" rx="4" fill="#cfc0a2" stroke="#7a6c55" stroke-width="2.6"/>
<rect x="16" y="2" width="108" height="10" rx="4" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
"""))

    # ---- KITCHEN COUNTER -------------------------------------------
    save_svg("environment/interiors/kitchen_counter.svg", wrap(160, 90, f"""
<ellipse cx="80" cy="84" rx="66" ry="7" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="18" width="144" height="18" rx="6" fill="#cfc6b2" stroke="#8a8271" stroke-width="3"/>
<rect x="10" y="36" width="140" height="44" rx="5" fill="{WOOD}" stroke="#4a3120" stroke-width="3.2"/>
<g fill="#8a5f3c" stroke="#4a3120" stroke-width="2"><rect x="20" y="42" width="38" height="32" rx="3"/><rect x="64" y="42" width="38" height="32" rx="3"/><rect x="108" y="42" width="34" height="32" rx="3"/></g>
<g fill="#e2c26a" stroke="#8a6a2b" stroke-width="1.4"><circle cx="52" cy="58" r="2.6"/><circle cx="96" cy="58" r="2.6"/><circle cx="136" cy="58" r="2.6"/></g>
<!-- pot + kettle -->
<path d="M26 8 h26 l-3 12 h-20 Z" fill="#8fa0a8" stroke="#4f5f66" stroke-width="2.2"/>
<ellipse cx="39" cy="8" rx="13" ry="3.4" fill="#c7d3d8" stroke="#4f5f66" stroke-width="1.8"/>
<path d="M104 6 h20 l-2 14 h-16 Z" fill="#c96a5a" stroke="#8f4538" stroke-width="2.2"/>
<path d="M124 10 q8 4 0 10" fill="none" stroke="#8f4538" stroke-width="2.4"/>
"""))

    # ---- DESK / JOURNAL --------------------------------------------
    save_svg("environment/interiors/desk_journal.svg", wrap(140, 84, f"""
<ellipse cx="70" cy="78" rx="56" ry="6" fill="#3b2a1f" opacity="0.2"/>
<rect x="10" y="20" width="120" height="16" rx="6" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<g fill="{WOOD_DARK}"><rect x="20" y="36" width="9" height="34" rx="3"/><rect x="111" y="36" width="9" height="34" rx="3"/></g>
<rect x="24" y="6" width="44" height="16" rx="3" fill="#f6efdd" stroke="#b9ab90" stroke-width="2"/>
<path d="M46 6 V22" stroke="#d9cbb0" stroke-width="1.6"/>
<g stroke="#b9ab90" stroke-width="1.2"><path d="M29 11 h12 M29 15 h10"/></g>
<!-- ink pot + quill -->
<rect x="82" y="8" width="12" height="12" rx="3" fill="#3a4650" stroke="#22303a" stroke-width="2"/>
<path d="M88 8 Q96 -4 104 2 Q98 8 90 8" fill="#f6efdd" stroke="#b9ab90" stroke-width="1.8"/>
"""))

    # ---- PHOTO FRAME ------------------------------------------------
    save_svg("environment/interiors/photo_frame.svg", wrap(72, 84, f"""
<rect x="6" y="6" width="60" height="72" rx="5" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<rect x="13" y="13" width="46" height="58" rx="3" fill="#e8dcc0" stroke="#8a9e9a" stroke-width="2"/>
<!-- faded sky + garden background inside the photograph -->
<rect x="15" y="15" width="42" height="34" rx="2" fill="#cfe4e0"/>
<ellipse cx="36" cy="52" rx="20" ry="13" fill="#8fae8b"/>
<g fill="#6f9a7f"><ellipse cx="24" cy="44" rx="8" ry="5"/><ellipse cx="49" cy="42" rx="7" ry="4.5"/></g>
<!-- two figures: grandparent and child, seen from behind -->
<g>
 <circle cx="29" cy="37" r="5.2" fill="#6a4530" stroke="#42291a" stroke-width="1.2"/>
 <path d="M23 45 q6 -7 12 0 l2 9 h-16 Z" fill="#8b6a4a" stroke="#5a3f28" stroke-width="1.2"/>
 <circle cx="43" cy="39" r="4.4" fill="#5b7a8c" stroke="#3b5566" stroke-width="1.2"/>
 <path d="M38 46 q5 -6 10 0 l1.6 8 h-13 Z" fill="#6b9676" stroke="#486b51" stroke-width="1.2"/>
</g>
<!-- sunlit corner of the photo -->
<path d="M15 15 h18 l-18 18 Z" fill="#fff8e0" opacity="0.7"/>
<!-- glass sheen across the frame -->
<path d="M17 66 L34 16 L40 16 L23 68 Z" fill="#ffffff" opacity="0.22"/>
"""))

    # ---- POTTING BENCH ---------------------------------------------
    save_svg("environment/interiors/potting_bench.svg", wrap(150, 96, f"""
<ellipse cx="75" cy="90" rx="60" ry="7" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="24" width="134" height="16" rx="5" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<g fill="{WOOD_DARK}"><rect x="18" y="40" width="10" height="42" rx="3"/><rect x="122" y="40" width="10" height="42" rx="3"/></g>
<rect x="30" y="44" width="90" height="8" rx="3" fill="#a87f52" stroke="#6d5136" stroke-width="2"/>
<!-- pots, soil, seedlings -->
<path d="M28 10 h20 l-3 14 h-14 Z" fill="#b96c4d" stroke="#6f3d2b" stroke-width="2.2"/>
<g fill="#5f9450"><ellipse cx="33" cy="6" rx="5" ry="3.4"/><ellipse cx="43" cy="5" rx="5" ry="3.4"/></g>
<path d="M58 8 h22 l-3 16 h-16 Z" fill="#c9885f" stroke="#8f5a3a" stroke-width="2.2"/>
<ellipse cx="69" cy="8" rx="11" ry="3" fill="#5a3b2a" stroke="#3b271c" stroke-width="1.6"/>
<g fill="#6baa58"><ellipse cx="65" cy="2" rx="4.4" ry="3"/><ellipse cx="73" cy="2" rx="4.4" ry="3"/></g>
<rect x="92" y="8" width="24" height="16" rx="3" fill="#8a6a4a" stroke="#5a412c" stroke-width="2.2"/>
<g fill="#6d4a31"><ellipse cx="98" cy="10" rx="5" ry="2.4"/><ellipse cx="108" cy="11" rx="5" ry="2.4"/></g>
<path d="M124 14 q-8 -10 -2 -16 q8 4 2 16 Z" fill="#6baa58" stroke="#3f6b32" stroke-width="1.8"/>
"""))

    # ---- WATER BARREL ----------------------------------------------
    save_svg("environment/interiors/water_barrel.svg", wrap(96, 106, f"""
<ellipse cx="48" cy="100" rx="36" ry="6" fill="#3b2a1f" opacity="0.22"/>
<path d="M18 26 H78 Q86 44 84 66 Q82 92 48 96 Q14 92 12 66 Q10 44 18 26 Z" fill="#c08a52" stroke="#5f4029" stroke-width="3.2" stroke-linejoin="round"/>
<path d="M19 44 H77 M15 64 H81 M18 84 H78" stroke="#7e8188" stroke-width="3.6" stroke-linecap="round"/>
<path d="M24 34 Q22 60 26 84" fill="none" stroke="#dcae78" stroke-width="3" stroke-linecap="round" opacity="0.8"/>
<ellipse cx="48" cy="26" rx="30" ry="8" fill="#6ccade" stroke="#377787" stroke-width="2.8"/>
<path d="M26 26 Q48 18 70 26" fill="none" stroke="#e2fbff" stroke-width="2.4" stroke-linecap="round" opacity="0.9"/>
<ellipse cx="58" cy="29" rx="5" ry="2" fill="#e2fbff" opacity="0.75"/>
"""))

    # ---- TOOL RACK -------------------------------------------------
    save_svg("environment/interiors/tool_rack.svg", wrap(120, 110, f"""
<rect x="8" y="8" width="104" height="12" rx="4" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<rect x="8" y="8" width="104" height="94" rx="4" fill="#a87f52" opacity="0.25"/>
<g stroke="#4a3120" stroke-width="2.4" fill="none"><path d="M18 20 V96 M40 20 V96 M62 20 V96 M84 20 V96 M104 20 V96"/></g>
<!-- shovel -->
<g><rect x="22" y="16" width="5" height="44" rx="2" fill="#a1713f" stroke="#543720" stroke-width="1.8"/>
<path d="M20 60 h9 l-2 16 q-2.5 4 -5 0 Z" fill="#c3ced3" stroke="#4a5960" stroke-width="1.8"/></g>
<!-- rake -->
<g><rect x="44" y="16" width="4.6" height="46" rx="2" fill="#a1713f" stroke="#543720" stroke-width="1.8"/>
<path d="M36 62 h20" stroke="#6d787e" stroke-width="3.4" stroke-linecap="round"/>
<path d="M38 64 v10 M43 64 v10 M48 64 v10 M53 64 v10" stroke="#4f595f" stroke-width="2" stroke-linecap="round"/></g>
<!-- trowel -->
<g><rect x="66" y="18" width="4.6" height="20" rx="2" fill="#a1713f" stroke="#543720" stroke-width="1.8"/>
<path d="M64 38 h9 l-4.5 18 Z" fill="#c3ced3" stroke="#4a5960" stroke-width="1.8"/></g>
<!-- watering can -->
<g><path d="M86 34 h20 q4 0 4 4 l-2 20 q0 4 -4 4 h-16 q-4 0 -4 -4 l-2 -20 q0 -4 4 -4 Z" fill="#5a9ab6" stroke="#2f5668" stroke-width="2.2"/>
<path d="M86 40 q-8 -10 2 -14" fill="none" stroke="#2f5668" stroke-width="2.4"/>
<path d="M106 40 l10 -8" stroke="#5a9ab6" stroke-width="4" stroke-linecap="round"/></g>
<!-- gloves -->
<g><path d="M22 78 q-4 -8 2 -10 q4 0 4 6 q2 -8 6 -6 q3 2 2 8 l-2 12 q-8 4 -12 -10 Z" fill="#6ca064" stroke="#3c6238" stroke-width="1.8"/></g>
"""))

    # ---- SHOP COUNTER ----------------------------------------------
    save_svg("environment/interiors/shop_counter.svg", wrap(180, 96, f"""
<ellipse cx="90" cy="90" rx="72" ry="7" fill="#3b2a1f" opacity="0.2"/>
<rect x="8" y="22" width="164" height="16" rx="6" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="3"/>
<rect x="12" y="38" width="156" height="44" rx="4" fill="{WOOD}" stroke="#4a3120" stroke-width="3.2"/>
<g fill="#8a5f3c" stroke="#4a3120" stroke-width="2"><rect x="24" y="44" width="44" height="32" rx="3"/><rect x="76" y="44" width="44" height="32" rx="3"/><rect x="128" y="44" width="32" height="32" rx="3"/></g>
<g stroke="#6d5136" stroke-width="1.4" opacity="0.8"><path d="M24 60 h44 M76 60 h44"/></g>
<!-- goods on top -->
<path d="M28 12 h24 l-3 10 h-18 Z" fill="#c9885f" stroke="#8f5a3a" stroke-width="2"/>
<g fill="#e8797e"><circle cx="34" cy="6" r="4"/><circle cx="44" cy="5" r="4"/><circle cx="39" cy="1" r="4"/></g>
<g fill="#e8b942"><circle cx="76" cy="14" r="5"/><circle cx="88" cy="13" r="5"/><circle cx="100" cy="14" r="5"/></g>
<g fill="#6ca058"><circle cx="126" cy="14" r="5"/><circle cx="138" cy="13" r="5"/></g>
<rect x="146" y="6" width="20" height="16" rx="3" fill="#f3e2be" stroke="#7a5a3c" stroke-width="2"/>
"""))

    # ---- INDOOR PLANT (decorative, new) ----------------------------
    save_svg("environment/interiors/indoor_plant.svg", wrap(80, 100, f"""
<ellipse cx="40" cy="94" rx="26" ry="5" fill="#3b2a1f" opacity="0.2"/>
<path d="M22 66 h36 l-5 26 q-13 4 -26 0 Z" fill="#b96c4d" stroke="#6f3d2b" stroke-width="2.6" stroke-linejoin="round"/>
<rect x="18" y="60" width="44" height="8" rx="3" fill="#cb8060" stroke="#6f3d2b" stroke-width="2.4"/>
<g fill="#5f9450" stroke="#3f6b32" stroke-width="2" stroke-linejoin="round">
 <path d="M40 60 Q20 46 18 26 Q36 30 40 50 Z"/><path d="M40 60 Q60 46 62 26 Q44 30 40 50 Z"/>
 <path d="M40 60 Q34 34 40 16 Q48 34 40 60 Z"/>
</g>
<g fill="#84b96c"><ellipse cx="30" cy="40" rx="5" ry="3" transform="rotate(-25 30 40)"/><ellipse cx="52" cy="36" rx="5" ry="3" transform="rotate(25 52 36)"/></g>
"""))

    # ---- FLOWER POT (decorative, new) ------------------------------
    save_svg("environment/interiors/flower_pot.svg", wrap(64, 76, f"""
<ellipse cx="32" cy="70" rx="22" ry="4" fill="#3b2a1f" opacity="0.2"/>
<path d="M18 44 h28 l-4 22 q-10 3 -20 0 Z" fill="#cb8060" stroke="#6f3d2b" stroke-width="2.4"/>
<rect x="14" y="38" width="36" height="8" rx="3" fill="#d89074" stroke="#6f3d2b" stroke-width="2.2"/>
<g fill="#e8797e" stroke="#a04a5e" stroke-width="1.6">
 <circle cx="26" cy="24" r="7"/><circle cx="38" cy="22" r="7"/><circle cx="32" cy="14" r="7"/>
</g>
<g fill="#f6cf6a"><circle cx="26" cy="24" r="2.6"/><circle cx="38" cy="22" r="2.6"/><circle cx="32" cy="14" r="2.6"/></g>
<path d="M32 34 V44" stroke="#4f7c48" stroke-width="2.6"/>
"""))

    # ---- WALL CLOCK / LAMP (decorative, new) ----------------------
    save_svg("environment/interiors/wall_lamp.svg", wrap(48, 68, f"""
<path d="M24 4 V16" stroke="#8a6a4a" stroke-width="2.6"/>
<path d="M12 16 h24 l-4 16 h-16 Z" fill="#f2d79a" stroke="#a88047" stroke-width="2.4" stroke-linejoin="round"/>
<ellipse cx="24" cy="34" rx="7" ry="3" fill="#fff3c9"/>
<g fill="#ffe9a4" opacity="0.8"><circle cx="24" cy="26" r="4"/></g>
<path d="M8 36 q16 14 32 0" fill="none" stroke="#ffe9a4" stroke-width="2" opacity="0.5"/>
"""))

    # ---- SHELF with jars (decorative, new) ------------------------
    save_svg("environment/interiors/shelf_jars.svg", wrap(96, 56, f"""
<rect x="4" y="34" width="88" height="8" rx="3" fill="{WOOD_LIGHT}" stroke="{WOOD_DARK}" stroke-width="2.4"/>
<g fill="#8a5f3c" stroke="#4a3120" stroke-width="1.6">
 <rect x="14" y="34" width="6" height="16" rx="2"/><rect x="76" y="34" width="6" height="16" rx="2"/>
</g>
<g>
 <rect x="14" y="14" width="16" height="20" rx="4" fill="#cfe4e0" stroke="#8a9e9a" stroke-width="1.8"/>
 <rect x="34" y="18" width="14" height="16" rx="4" fill="#f2d79a" stroke="#a88047" stroke-width="1.8"/>
 <rect x="52" y="12" width="16" height="22" rx="4" fill="#e0c0a0" stroke="#a07c5c" stroke-width="1.8"/>
 <rect x="72" y="20" width="12" height="14" rx="3" fill="#d8b8c8" stroke="#a07c8c" stroke-width="1.8"/>
</g>
<g fill="#8a6a4a" opacity="0.8"><rect x="13" y="12" width="18" height="4" rx="2"/><rect x="51" y="10" width="18" height="4" rx="2"/></g>
"""))


# ================================================================ INTERIOR SHELLS
def generate_interior_shells() -> None:

    def floor(name: str, plank: str, plank_alt: str, seam: str, tile_w: int = 128, tile_h: int = 128) -> None:
        # Seamlessly tileable planks: planks butt together (no transparent
        # gaps), rows align to the tile edges and no per-tile vignette is
        # baked in (that caused a brick-like pattern when repeated).
        rows = []
        plank_h = 32
        for row in range(tile_h // plank_h):
            y = row * plank_h
            offset = 0 if row % 2 == 0 else 40
            for col in range(-2, 5):
                x = col * 80 + offset
                col_fill = plank if (col + row) % 2 == 0 else plank_alt
                rows.append(
                    f'<rect x="{x}" y="{y}" width="80" height="{plank_h}" fill="{col_fill}"/>'
                )
                rows.append(
                    f'<path d="M{x} {y+plank_h} h80" stroke="{seam}" stroke-width="1.6" opacity="0.75"/>'
                )
                rows.append(
                    f'<path d="M{x} {y} v{plank_h}" stroke="{seam}" stroke-width="1.4" opacity="0.55"/>'
                )
                rows.append(
                    f'<path d="M{x+10} {y+11} h58" stroke="{seam}" stroke-width="1" opacity="0.22"/>'
                )
        body = f'<rect width="{tile_w}" height="{tile_h}" fill="{plank}"/>\n' + "\n".join(rows)
        save_svg(f"environment/interiors/{name}", svg(tile_w, tile_h, body))

    floor("floor_wood.svg", "#c79a68", "#bd8f5e", "#a0764a")
    floor("floor_stone.svg", "#b9b2a2", "#b0a898", "#918a7b")
    floor("floor_tile.svg", "#d8cfbc", "#d0c6b1", "#b0a58e")

    # ---- stone flagstones: proper square slabs, not planks ----------
    slabs = []
    slab_size = 64
    r = rng(313)
    for gy in range(0, 128, slab_size):
        for gx in range(0, 128, slab_size):
            tone = r.choice(["#bcb5a5", "#b3ab9b", "#c2bbab", "#aea695"])
            slabs.append(
                f'<rect x="{gx}" y="{gy}" width="{slab_size}" height="{slab_size}" fill="{tone}"/>'
            )
            slabs.append(
                f'<path d="M{gx} {gy+slab_size} h{slab_size} M{gx+slab_size} {gy} v{slab_size}" '
                f'stroke="#8f8778" stroke-width="2.2" opacity="0.75"/>'
            )
            # light bevel on the top-left of each slab
            slabs.append(
                f'<path d="M{gx+2} {gy+slab_size-2} v-{slab_size-4} h{slab_size-4}" '
                f'stroke="#d5cfc2" stroke-width="1.6" opacity="0.6" fill="none"/>'
            )
            for _ in range(3):
                sx = gx + r.uniform(8, slab_size - 8)
                sy = gy + r.uniform(8, slab_size - 8)
                slabs.append(
                    f'<ellipse cx="{sx:.0f}" cy="{sy:.0f}" rx="{r.uniform(1.5,4):.1f}" '
                    f'ry="{r.uniform(1,2.6):.1f}" fill="#9a9282" opacity="0.35"/>'
                )
    save_svg(
        "environment/interiors/floor_stone.svg",
        svg(128, 128, '<rect width="128" height="128" fill="#b6af9f"/>\n' + "\n".join(slabs)),
    )

    # ---- ceramic tiles: clean diamond-free grid with grout ----------
    tiles = ['<rect width="128" height="128" fill="#b9ae95"/>']
    t = 64
    for ty in range(0, 128, t):
        for tx in range(0, 128, t):
            tone = "#ded5c2" if ((tx // t) + (ty // t)) % 2 == 0 else "#d5cbb6"
            tiles.append(
                f'<rect x="{tx+2}" y="{ty+2}" width="{t-4}" height="{t-4}" rx="3" fill="{tone}"/>'
            )
            tiles.append(
                f'<path d="M{tx+7} {ty+t-7} v-{t-14} h{t-14}" stroke="#f2ebdd" '
                f'stroke-width="2" opacity="0.55" fill="none"/>'
            )
    save_svg(
        "environment/interiors/floor_tile.svg",
        svg(128, 128, "\n".join(tiles)),
    )

    # wall panel with wainscot
    save_svg("environment/interiors/wall_panel.svg", svg(256, 128, f"""
<defs>
 <linearGradient id="wallG" x1="0" y1="0" x2="0" y2="1">
  <stop stop-color="#f6ead1"/><stop offset="0.72" stop-color="#eeddbf"/><stop offset="1" stop-color="#e4cfa9"/>
 </linearGradient>
</defs>
<rect width="256" height="128" fill="url(#wallG)"/>
<g stroke="#e0c9a1" stroke-width="1.2" opacity="0.55">
 <path d="M0 24 H256 M0 52 H256 M0 80 H256"/>
</g>
<rect x="0" y="88" width="256" height="40" fill="#cfa877"/>
<g stroke="#b28b5d" stroke-width="1.6">
 <path d="M0 96 H256 M0 112 H256 M0 88 V128 M40 88 V128 M80 88 V128 M120 88 V128 M160 88 V128 M200 88 V128 M240 88 V128"/>
</g>
<rect x="0" y="84" width="256" height="6" fill="#a87f52"/>
<rect x="0" y="0" width="256" height="5" fill="#c9a878"/>
"""))


# ================================================================ PLAZA PAVING
def generate_plaza_cobbles() -> None:
    """A single baked paved disc for the village square.

    Matches the warm packed-earth / flagstone language of the garden paths
    so the plaza reads as paving rather than a grey concrete pad. Canvas
    256x176, ellipse ~ (128,88) r=(116,76).
    """
    r = rng(0xC0BB1E)
    cx, cy, rx, ry = 128.0, 88.0, 116.0, 76.0

    # --- Warm sand/earth base with soft blotches -----------------------
    blotches = []
    for _ in range(40):
        a = r.uniform(0, math.tau)
        d = r.uniform(0, 0.92)
        x = cx + math.cos(a) * rx * d
        y = cy + math.sin(a) * ry * d
        blotches.append(
            f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{r.uniform(5,13):.1f}" '
            f'ry="{r.uniform(3,7):.1f}" fill="{r.choice(["#e4d3ae", "#d9c49c", "#cfb78d"])}" '
            f'opacity="{r.uniform(0.25,0.5):.2f}"/>'
        )

    # --- Irregular flagstones laid in loose rows ----------------------
    stones = []
    row_y = 20.0
    row_i = 0
    while row_y < 160.0:
        x = 12.0 + (18.0 if row_i % 2 else 0.0)
        while x < 244.0:
            w = r.uniform(20, 34)
            h = r.uniform(13, 19)
            sx = x + w / 2
            sy = row_y + h / 2
            # Clip stones to the disc.
            nx = (sx - cx) / rx
            ny = (sy - cy) / ry
            if nx * nx + ny * ny <= 0.98:
                tone = r.choice(["#e8d5b0", "#ddc79e", "#d2b990", "#e3cea6"])
                rot = r.uniform(-6, 6)
                stones.append(
                    f'<g transform="rotate({rot:.1f} {sx:.1f} {sy:.1f})">'
                    f'<rect x="{x+1:.1f}" y="{row_y+1:.1f}" width="{w-2:.1f}" height="{h-2:.1f}" '
                    f'rx="{r.uniform(3,5):.1f}" fill="{tone}" stroke="#b39468" stroke-width="1"/>'
                    f'<path d="M{x+4:.1f} {row_y+4:.1f} h{w*0.45:.1f}" stroke="#f3e6c8" '
                    f'stroke-width="1.4" stroke-linecap="round" opacity="0.7"/>'
                    f'</g>'
                )
            x += w + r.uniform(3, 6)
        row_y += r.uniform(20, 24)
        row_i += 1

    # --- Kerb: a ring of warm stone blocks around the rim --------------
    kerb = []
    for i in range(64):
        angle = math.tau * i / 64.0
        x = cx + math.cos(angle) * (rx + 3.0)
        y = cy + math.sin(angle) * (ry + 3.0)
        rot = math.degrees(angle) + 90.0
        kerb.append(
            f'<g transform="rotate({rot:.1f} {x:.1f} {y:.1f})">'
            f'<rect x="{x-5.4:.1f}" y="{y-2.6:.1f}" width="10.8" height="5.2" rx="1.8" '
            f'fill="#cdb289" stroke="#9c7f56" stroke-width="0.9"/>'
            f'<path d="M{x-3.6:.1f} {y-1.0:.1f} h7.2" stroke="#f2e4c6" stroke-width="0.7" '
            f'stroke-linecap="round" opacity="0.6"/></g>'
        )

    body = f"""
<defs>
 <radialGradient id="plazaBase" cx="0.5" cy="0.45" r="0.55">
  <stop offset="0" stop-color="#ecd9b4"/>
  <stop offset="1" stop-color="#d2b98e"/>
 </radialGradient>
 <radialGradient id="plazaShade" cx="0.5" cy="0.42" r="0.55">
  <stop offset="0.62" stop-color="#000000" stop-opacity="0"/>
  <stop offset="1" stop-color="#3a2a18" stop-opacity="0.18"/>
 </radialGradient>
</defs>
<!-- soft shadow under the disc so it sits in the grass -->
<ellipse cx="{cx}" cy="{cy+5}" rx="{rx+6}" ry="{ry+6}" fill="#2c422c" opacity="0.18"/>
<!-- warm packed-earth base that matches the garden paths -->
<ellipse cx="{cx}" cy="{cy}" rx="{rx+2}" ry="{ry+2}" fill="#bc9f72"/>
<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="url(#plazaBase)"/>
{''.join(blotches)}
{''.join(stones)}
{''.join(kerb)}
<ellipse cx="{cx}" cy="{cy}" rx="{rx+2}" ry="{ry+2}" fill="url(#plazaShade)"/>
"""
    save_svg("environment/decorations/plaza_cobbles.svg", svg(256, 176, body))


