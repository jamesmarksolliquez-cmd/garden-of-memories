"""Generate cohesive, high-craft local SVG artwork for Garden of Memories."""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"


def save_svg(rel_path: str, content: str) -> None:
    target = ASSETS / rel_path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(content.strip() + "\n", encoding="utf-8")


def generate_grounds_and_paths() -> None:
    # 1920x1280 lush meadow ground
    flowers = []
    flower_coords = [
        (165, 920), (210, 965), (255, 915), (340, 995), (395, 945), (430, 1005),
        (185, 1015), (305, 1020), (140, 620), (175, 670), (1420, 1030), (1475, 1005),
        (1685, 965), (1735, 1010), (1650, 320), (1720, 360), (720, 295), (840, 290),
        (1080, 295), (560, 1140), (760, 1155), (980, 1145), (1240, 1150), (1620, 1130),
        (220, 295), (410, 285), (1540, 285), (1120, 740), (1320, 740),
    ]
    colors = ["#fff4da", "#f4b8c4", "#f7dc7a", "#d6c8f5"]
    for i, (fx, fy) in enumerate(flower_coords):
        col = colors[i % len(colors)]
        flowers.append(
            f'<g transform="translate({fx},{fy})">'
            f'<path d="M0 4v10" stroke="#577d48" stroke-width="2" stroke-linecap="round"/>'
            f'<circle cx="-4" cy="2" r="3.2" fill="{col}"/><circle cx="4" cy="2" r="3.2" fill="{col}"/>'
            f'<circle cx="0" cy="-2" r="3.2" fill="{col}"/><circle cx="0" cy="5" r="3.2" fill="{col}"/>'
            f'<circle cx="0" cy="2" r="2.2" fill="#e6ac3e"/></g>'
        )

    save_svg(
        "backgrounds/garden_day.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1280" viewBox="0 0 1920 1280">
 <defs>
  <linearGradient id="meadow" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="#b9d69c"/>
   <stop offset="0.45" stop-color="#a5c78a"/>
   <stop offset="1" stop-color="#8bb174"/>
  </linearGradient>
  <pattern id="grassTufts" width="96" height="78" patternUnits="userSpaceOnUse">
   <path d="M16 42q3-10 6-14m-1 13q5-7 10-7M64 24q2-8 5-11m-1 11q5-6 8-6" fill="none" stroke="#6c9159" stroke-width="2.2" stroke-linecap="round" opacity="0.28"/>
   <circle cx="44" cy="60" r="1.6" fill="#f3ebc8" opacity="0.38"/>
   <circle cx="82" cy="48" r="1.4" fill="#d9ebb8" opacity="0.42"/>
  </pattern>
  <radialGradient id="clearing" cx="0.5" cy="0.5" r="0.5">
   <stop offset="0" stop-color="#d4e4b4" stop-opacity="0.72"/>
   <stop offset="1" stop-color="#d4e4b4" stop-opacity="0"/>
  </radialGradient>
 </defs>
 <rect width="1920" height="1280" fill="url(#meadow)"/>
 <rect width="1920" height="1280" fill="url(#grassTufts)"/>
 <!-- Sunlit grass clearings -->
 <ellipse cx="320" cy="460" rx="220" ry="150" fill="url(#clearing)"/>
 <ellipse cx="835" cy="640" rx="340" ry="230" fill="url(#clearing)"/>
 <ellipse cx="300" cy="940" rx="230" ry="155" fill="url(#clearing)"/>
 <ellipse cx="1360" cy="410" rx="220" ry="145" fill="url(#clearing)"/>
 <ellipse cx="1450" cy="870" rx="260" ry="185" fill="url(#clearing)"/>
 <ellipse cx="1220" cy="700" rx="180" ry="130" fill="url(#clearing)"/>
 <!-- Rich central garden court lawn -->
 <rect x="530" y="455" width="615" height="415" rx="32" fill="#92b979" opacity="0.55"/>
 <rect x="542" y="467" width="591" height="391" rx="26" fill="none" stroke="#769d61" stroke-width="4" opacity="0.4"/>
 <!-- Gathering plaza cobblestone circle -->
 <ellipse cx="1220" cy="710" rx="108" ry="82" fill="#d4c39c" opacity="0.65"/>
 <ellipse cx="1220" cy="710" rx="94" ry="70" fill="none" stroke="#bfa97c" stroke-width="3" opacity="0.55"/>
 <!-- Flower court meadow accent -->
 <ellipse cx="290" cy="960" rx="165" ry="96" fill="#c7db9e" opacity="0.62"/>
 <!-- Scattered garden wildflowers -->
 {''.join(flowers)}
</svg>
""",
    )

    # Natural packed-earth & stone pathways with soft organic edges (no black outlines!)
    stones = [
        (320, 520), (336, 548), (495, 430), (508, 510), (488, 635), (502, 760), (492, 910),
        (585, 382), (710, 392), (835, 378), (960, 340), (1080, 386), (1220, 465), (1215, 585),
        (1228, 825), (1212, 955), (1340, 595), (1465, 590), (1360, 900), (1470, 908),
        (375, 845), (380, 1072), (540, 1080), (700, 1070), (860, 1082), (1020, 1072), (1180, 1078), (1350, 1074),
        (650, 260), (800, 264), (1100, 258),
    ]
    stone_svg = "".join(
        f'<ellipse cx="{sx}" cy="{sy}" rx="12" ry="7" fill="#ede0c2" opacity="0.62"/>'
        f'<ellipse cx="{sx+18}" cy="{sy+11}" rx="8" ry="5" fill="#c7b084" opacity="0.5"/>'
        for sx, sy in stones
    )

    path_d = " ".join([
        "M 320 485 L 320 555 Q 320 585 355 585 L 495 585",  # Farmhouse porch to west lane
        "M 495 385 L 495 1075",  # West garden avenue
        "M 495 385 L 1360 385",  # North avenue to Greenhouse
        "M 960 385 L 960 225",   # Spur up to creek bridge
        "M 560 265 L 1160 265",  # Scenic creekside walkway
        "M 1220 385 L 1220 1075", # East plaza avenue
        "M 1220 595 L 1620 595", # Shed spur
        "M 1220 900 L 1535 900", # Market spur
        "M 495 845 L 270 845 L 270 1075", # Flower shop & flower garden path
        "M 270 1075 L 1535 1075 L 1535 900", # Wide open bottom pathway connecting all south zones!
    ])

    save_svg(
        "environment/paths/garden_paths.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1280" viewBox="0 0 1920 1280">
 <defs>
  <linearGradient id="pathFill" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="#ead7ae"/>
   <stop offset="1" stop-color="#d7bc8c"/>
  </linearGradient>
 </defs>
 <!-- Soft grass-earth transition -->
 <path d="{path_d}" fill="none" stroke="#9ab476" stroke-width="94" stroke-linecap="round" stroke-linejoin="round" opacity="0.55"/>
 <!-- Packed earth outer edge -->
 <path d="{path_d}" fill="none" stroke="#bfa275" stroke-width="80" stroke-linecap="round" stroke-linejoin="round" opacity="0.72"/>
 <!-- Main warm sandy gravel path -->
 <path d="{path_d}" fill="none" stroke="url(#pathFill)" stroke-width="68" stroke-linecap="round" stroke-linejoin="round"/>
 <!-- Soft sunlit center wear -->
 <path d="{path_d}" fill="none" stroke="#f2e4c2" stroke-width="34" stroke-linecap="round" stroke-linejoin="round" opacity="0.45"/>
 {stone_svg}
</svg>
""",
    )


def generate_creek_and_bridge() -> None:
    save_svg(
        "environment/water/creek.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="240" viewBox="0 0 1920 240">
 <defs>
  <linearGradient id="waterGrad" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="#4ea8b8"/>
   <stop offset="0.5" stop-color="#62c0cb"/>
   <stop offset="1" stop-color="#4295a6"/>
  </linearGradient>
 </defs>
 <!-- Soft mossy bank -->
 <path d="M-20 128 Q 260 88 520 122 T 1040 116 T 1560 124 T 1940 115" fill="none" stroke="#85a86d" stroke-width="118" stroke-linecap="round"/>
 <path d="M-20 128 Q 260 88 520 122 T 1040 116 T 1560 124 T 1940 115" fill="none" stroke="#cbb689" stroke-width="96" stroke-linecap="round" opacity="0.88"/>
 <!-- Turquoise creek water -->
 <path d="M-20 128 Q 260 88 520 122 T 1040 116 T 1560 124 T 1940 115" fill="none" stroke="url(#waterGrad)" stroke-width="76" stroke-linecap="round"/>
 <!-- Light current stream lines -->
 <path d="M-20 125 Q 260 85 520 119 T 1040 113 T 1560 121 T 1940 112" fill="none" stroke="#a8e8ea" stroke-width="16" stroke-linecap="round" opacity="0.45"/>
 <!-- Riverbank stones and reeds -->
 <g fill="#9ba296" stroke="#6d7669" stroke-width="2">
  <ellipse cx="145" cy="170" rx="16" ry="9"/><ellipse cx="172" cy="175" rx="10" ry="6"/>
  <ellipse cx="485" cy="164" rx="15" ry="8"/><ellipse cx="735" cy="168" rx="18" ry="10"/>
  <ellipse cx="1185" cy="165" rx="16" ry="9"/><ellipse cx="1510" cy="172" rx="17" ry="9"/>
  <ellipse cx="1760" cy="164" rx="14" ry="8"/>
 </g>
 <!-- Lily pads -->
 <g fill="#5b9658" stroke="#3f6e40" stroke-width="2">
  <circle cx="320" cy="118" r="10"/><circle cx="640" cy="132" r="9"/><circle cx="1310" cy="120" r="11"/>
 </g>
 <circle cx="322" cy="116" r="4" fill="#f7dce3"/>
 <circle cx="1312" cy="118" r="4.5" fill="#fff1d0"/>
</svg>
""",
    )

    save_svg(
        "environment/water/creek_ripples.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="240" viewBox="0 0 1920 240">
 <g fill="none" stroke="#dbf8f7" stroke-width="3" stroke-linecap="round" opacity="0.65">
  <path d="M80 122 q32-7 64 0"/><path d="M260 108 q38-8 72 2"/><path d="M460 128 q30-6 60 0"/>
  <path d="M680 118 q35-7 70 1"/><path d="M880 124 q28-6 58 0"/><path d="M1120 112 q36-8 72 2"/>
  <path d="M1380 124 q34-7 68 0"/><path d="M1610 116 q35-7 70 1"/><path d="M1800 120 q30-6 60 0"/>
 </g>
</svg>
""",
    )

    save_svg(
        "environment/water/wooden_bridge.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="150" height="146" viewBox="0 0 150 146">
 <rect x="18" y="14" width="114" height="118" rx="8" fill="#5e412c" opacity="0.22"/>
 <rect x="22" y="10" width="106" height="124" rx="6" fill="#a8764b" stroke="#5d3f2b" stroke-width="4"/>
 <g stroke="#6c4932" stroke-width="3">
  <line x1="24" y1="26" x2="126" y2="26"/><line x1="24" y1="42" x2="126" y2="42"/>
  <line x1="24" y1="58" x2="126" y2="58"/><line x1="24" y1="74" x2="126" y2="74"/>
  <line x1="24" y1="90" x2="126" y2="90"/><line x1="24" y1="106" x2="126" y2="106"/>
  <line x1="24" y1="122" x2="126" y2="122"/>
 </g>
 <!-- Side rails & corner posts -->
 <rect x="14" y="6" width="12" height="132" rx="4" fill="#c99560" stroke="#5d3f2b" stroke-width="3.5"/>
 <rect x="124" y="6" width="12" height="132" rx="4" fill="#c99560" stroke="#5d3f2b" stroke-width="3.5"/>
 <g fill="#dfb077" stroke="#5d3f2b" stroke-width="3">
  <rect x="11" y="4" width="18" height="16" rx="4"/><rect x="121" y="4" width="18" height="16" rx="4"/>
  <rect x="11" y="124" width="18" height="16" rx="4"/><rect x="121" y="124" width="18" height="16" rx="4"/>
 </g>
</svg>
""",
    )


def generate_buildings() -> None:
    save_svg(
        "environment/buildings/farmhouse_v2.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="280" height="240" viewBox="0 0 280 240">
 <defs>
  <linearGradient id="fhWall" x2="0" y2="1"><stop stop-color="#faebc8"/><stop offset="1" stop-color="#dec18b"/></linearGradient>
  <linearGradient id="fhRoof" x2="0" y2="1"><stop stop-color="#c47357"/><stop offset="1" stop-color="#8b4b3d"/></linearGradient>
 </defs>
 <ellipse cx="140" cy="216" rx="116" ry="16" fill="#354d38" opacity="0.24"/>
 <!-- Stone Chimney -->
 <rect x="192" y="24" width="28" height="62" rx="4" fill="#a89e8c" stroke="#5c5347" stroke-width="4"/>
 <rect x="188" y="20" width="36" height="10" rx="3" fill="#8f8574" stroke="#5c5347" stroke-width="3"/>
 <!-- Walls -->
 <path d="M38 102 L140 34 L242 102 V206 H38 Z" fill="url(#fhWall)" stroke="#6c4b36" stroke-width="5.5" stroke-linejoin="round"/>
 <!-- Timber trim -->
 <line x1="42" y1="108" x2="238" y2="108" stroke="#966844" stroke-width="6"/>
 <line x1="44" y1="108" x2="44" y2="204" stroke="#966844" stroke-width="6"/>
 <line x1="236" y1="108" x2="236" y2="204" stroke="#966844" stroke-width="6"/>
 <!-- Roof -->
 <path d="M18 106 L140 16 L262 106 L252 120 L140 38 L28 120 Z" fill="url(#fhRoof)" stroke="#5c352d" stroke-width="5.5" stroke-linejoin="round"/>
 <path d="M52 88 L140 24 L228 88 M68 74 L140 22 L212 74" fill="none" stroke="#df997a" stroke-width="3.5" opacity="0.65"/>
 <!-- Attic round window -->
 <circle cx="140" cy="76" r="14" fill="#9bc2bc" stroke="#6c4b36" stroke-width="4"/>
 <line x1="140" y1="62" x2="140" y2="90" stroke="#f7e6c4" stroke-width="2.5"/>
 <line x1="126" y1="76" x2="154" y2="76" stroke="#f7e6c4" stroke-width="2.5"/>
 <!-- Front arched door -->
 <path d="M110 132 Q140 108 170 132 V206 H110 Z" fill="#8b5a3c" stroke="#553726" stroke-width="4.5"/>
 <rect x="119" y="138" width="42" height="62" rx="4" fill="#9d6947"/>
 <circle cx="153" cy="172" r="3.5" fill="#f3d485"/>
 <!-- Door lantern -->
 <rect x="176" y="140" width="12" height="16" rx="3" fill="#ffe394" stroke="#614632" stroke-width="2.5"/>
 <!-- Windows + flower boxes -->
 <g stroke="#6c4b36" stroke-width="4">
  <rect x="56" y="128" width="38" height="38" rx="4" fill="#95c0bd"/>
  <rect x="186" y="128" width="38" height="38" rx="4" fill="#95c0bd"/>
 </g>
 <path d="M75 128v38M56 147h38M205 128v38M186 147h38" stroke="#f9e8c8" stroke-width="2.8"/>
 <rect x="52" y="164" width="46" height="12" rx="3" fill="#8c5f3f" stroke="#593c28" stroke-width="2.5"/>
 <rect x="182" y="164" width="46" height="12" rx="3" fill="#8c5f3f" stroke="#593c28" stroke-width="2.5"/>
 <g fill="#e8797e"><circle cx="62" cy="162" r="4.5"/><circle cx="76" cy="160" r="4.5"/><circle cx="88" cy="162" r="4.5"/><circle cx="192" cy="162" r="4.5"/><circle cx="206" cy="160" r="4.5"/><circle cx="218" cy="162" r="4.5"/></g>
 <!-- Stone step -->
 <rect x="96" y="203" width="88" height="13" rx="4" fill="#cfc0a2" stroke="#766852" stroke-width="3"/>
</svg>
""",
    )

    save_svg(
        "environment/buildings/greenhouse.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="260" height="210" viewBox="0 0 260 210">
 <defs>
  <linearGradient id="ghGlass" x2="0" y2="1"><stop stop-color="#d7f0e2" stop-opacity="0.93"/><stop offset="1" stop-color="#8ec4b0" stop-opacity="0.92"/></linearGradient>
 </defs>
 <ellipse cx="130" cy="188" rx="108" ry="14" fill="#354d38" opacity="0.22"/>
 <path d="M30 96 L130 22 L230 96 V178 H30 Z" fill="url(#ghGlass)" stroke="#4f6351" stroke-width="5.5" stroke-linejoin="round"/>
 <!-- Brick base -->
 <rect x="30" y="156" width="200" height="22" rx="3" fill="#a8735b" stroke="#5e4033" stroke-width="4"/>
 <!-- Plants visible inside -->
 <g fill="#4c8452">
  <ellipse cx="64" cy="144" rx="18" ry="14"/><ellipse cx="88" cy="148" rx="14" ry="11"/>
  <ellipse cx="176" cy="145" rx="18" ry="14"/><ellipse cx="198" cy="148" rx="13" ry="10"/>
 </g>
 <g fill="#f0c95d"><circle cx="64" cy="136" r="4"/><circle cx="176" cy="137" r="4"/></g>
 <!-- Iron & wood mullions -->
 <path d="M130 24 V178 M78 60 V156 M182 60 V156 M34 96 H226" stroke="#5a6e59" stroke-width="5"/>
 <path d="M18 98 L130 14 L242 98 L234 110 L130 32 L26 110 Z" fill="#6b846b" stroke="#455644" stroke-width="4.5" stroke-linejoin="round"/>
 <!-- Glass reflections -->
 <path d="M48 92 L130 34 L212 92" fill="none" stroke="#f2fbf7" stroke-width="3" opacity="0.78"/>
 <!-- Double entrance door -->
 <rect x="106" y="112" width="48" height="66" rx="4" fill="#7c563d" stroke="#4e3627" stroke-width="4"/>
 <rect x="112" y="118" width="16" height="36" rx="2" fill="#bfe3d8"/>
 <rect x="132" y="118" width="16" height="36" rx="2" fill="#bfe3d8"/>
 <circle cx="126" cy="150" r="2.5" fill="#f0d17d"/><circle cx="134" cy="150" r="2.5" fill="#f0d17d"/>
</svg>
""",
    )

    save_svg(
        "environment/buildings/storage_shed.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="210" height="180" viewBox="0 0 210 180">
 <defs>
  <linearGradient id="shWall" x2="0" y2="1"><stop stop-color="#dfb882"/><stop offset="1" stop-color="#b48955"/></linearGradient>
  <linearGradient id="shRoof" x2="0" y2="1"><stop stop-color="#6b8a6c"/><stop offset="1" stop-color="#486650"/></linearGradient>
 </defs>
 <ellipse cx="105" cy="160" rx="88" ry="13" fill="#354d38" opacity="0.22"/>
 <path d="M32 70 L105 20 L178 70 V152 H32 Z" fill="url(#shWall)" stroke="#5f4432" stroke-width="5" stroke-linejoin="round"/>
 <path d="M18 72 L105 12 L192 72 L184 84 L105 28 L26 84 Z" fill="url(#shRoof)" stroke="#3b5140" stroke-width="5" stroke-linejoin="round"/>
 <!-- Barn Door -->
 <rect x="78" y="92" width="54" height="60" rx="3" fill="#82583b" stroke="#533827" stroke-width="4"/>
 <path d="M82 96 L128 148 M128 96 L82 148" stroke="#68452e" stroke-width="3"/>
 <circle cx="122" cy="124" r="3" fill="#efd086"/>
 <!-- Window -->
 <rect x="44" y="88" width="24" height="26" rx="3" fill="#a8cec7" stroke="#5f4432" stroke-width="3"/>
 <path d="M56 88v26M44 101h24" stroke="#f2e1be" stroke-width="2"/>
 <!-- Watering can & crate prop beside shed -->
 <rect x="142" y="130" width="26" height="22" rx="3" fill="#9c7046" stroke="#5a3f29" stroke-width="2.5"/>
 <circle cx="155" cy="122" r="8" fill="#5e98b0" stroke="#3c6272" stroke-width="2.5"/>
</svg>
""",
    )

    save_svg(
        "environment/buildings/market_stall.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="260" height="205" viewBox="0 0 260 205">
 <defs>
  <linearGradient id="mkWall" x2="0" y2="1"><stop stop-color="#f2ddb4"/><stop offset="1" stop-color="#cca972"/></linearGradient>
 </defs>
 <ellipse cx="130" cy="184" rx="112" ry="14" fill="#354d38" opacity="0.23"/>
 <!-- Market Hall Building -->
 <path d="M36 74 L130 22 L224 74 V174 H36 Z" fill="url(#mkWall)" stroke="#684a35" stroke-width="5" stroke-linejoin="round"/>
 <path d="M22 76 L130 14 L238 76 L230 88 L130 30 L30 88 Z" fill="#a85c4a" stroke="#5f342c" stroke-width="5" stroke-linejoin="round"/>
 <!-- Striped Market Awning -->
 <rect x="28" y="84" width="204" height="26" rx="5" fill="#b45949" stroke="#64372d" stroke-width="4"/>
 <path d="M52 84v26M86 84v26M120 84v26M154 84v26M188 84v26" stroke="#f7ead0" stroke-width="14"/>
 <rect x="28" y="84" width="204" height="26" rx="5" fill="none" stroke="#64372d" stroke-width="4"/>
 <!-- Entrance Door -->
 <rect x="108" y="114" width="44" height="60" rx="4" fill="#7c5238" stroke="#4f3424" stroke-width="4"/>
 <circle cx="144" cy="146" r="3" fill="#f3d485"/>
 <!-- Outdoor Produce Displays -->
 <rect x="44" y="138" width="54" height="32" rx="4" fill="#9a6b44" stroke="#583c28" stroke-width="3"/>
 <rect x="162" y="138" width="54" height="32" rx="4" fill="#9a6b44" stroke="#583c28" stroke-width="3"/>
 <circle cx="58" cy="134" r="7" fill="#e98443"/><circle cx="72" cy="133" r="7" fill="#dc574b"/><circle cx="86" cy="135" r="7" fill="#e6be4c"/>
 <circle cx="176" cy="134" r="7" fill="#d95663"/><circle cx="190" cy="133" r="7" fill="#6ca058"/><circle cx="204" cy="135" r="7" fill="#e78e46"/>
</svg>
""",
    )

    save_svg(
        "environment/buildings/flower_shop.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="240" height="200" viewBox="0 0 240 200">
 <defs>
  <linearGradient id="fsWall" x2="0" y2="1"><stop stop-color="#f7efe0"/><stop offset="1" stop-color="#ded0b8"/></linearGradient>
  <linearGradient id="fsRoof" x2="0" y2="1"><stop stop-color="#877ea3"/><stop offset="1" stop-color="#60577c"/></linearGradient>
 </defs>
 <ellipse cx="120" cy="180" rx="100" ry="14" fill="#354d38" opacity="0.22"/>
 <path d="M34 80 L120 22 L206 80 V172 H34 Z" fill="url(#fsWall)" stroke="#5c515d" stroke-width="5" stroke-linejoin="round"/>
 <path d="M20 82 L120 14 L220 82 L212 94 L120 30 L28 94 Z" fill="url(#fsRoof)" stroke="#48405c" stroke-width="5" stroke-linejoin="round"/>
 <!-- Flower Signboard -->
 <circle cx="120" cy="60" r="14" fill="#f7e6bf" stroke="#6d5642" stroke-width="3"/>
 <circle cx="120" cy="60" r="6" fill="#e06e84"/>
 <!-- Arched Shop Door -->
 <path d="M98 112 Q120 92 142 112 V172 H98 Z" fill="#779b8a" stroke="#4b685a" stroke-width="4"/>
 <circle cx="134" cy="144" r="3" fill="#f3d485"/>
 <!-- Window Flower Displays -->
 <rect x="48" y="108" width="38" height="34" rx="4" fill="#b4d9d4" stroke="#5c515d" stroke-width="3.5"/>
 <rect x="154" y="108" width="38" height="34" rx="4" fill="#b4d9d4" stroke="#5c515d" stroke-width="3.5"/>
 <rect x="44" y="140" width="46" height="12" rx="3" fill="#8f6344" stroke="#563c28" stroke-width="2.5"/>
 <rect x="150" y="140" width="46" height="12" rx="3" fill="#8f6344" stroke="#563c28" stroke-width="2.5"/>
 <g fill="#eb8297"><circle cx="56" cy="138" r="5"/><circle cx="70" cy="136" r="5"/><circle cx="82" cy="138" r="5"/></g>
 <g fill="#f0c858"><circle cx="160" cy="138" r="5"/><circle cx="174" cy="136" r="5"/><circle cx="186" cy="138" r="5"/></g>
</svg>
""",
    )


def generate_trees_and_props() -> None:
    save_svg(
        "environment/trees/flowering_tree.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="190" viewBox="0 0 160 190">
 <ellipse cx="80" cy="172" rx="44" ry="12" fill="#354d38" opacity="0.22"/>
 <path d="M68 170 Q72 135 66 108 H94 Q88 135 92 170 Z" fill="#7c573c" stroke="#523928" stroke-width="4"/>
 <circle cx="56" cy="86" r="34" fill="#eaa6b8" stroke="#b56c80" stroke-width="4"/>
 <circle cx="104" cy="86" r="34" fill="#eaa6b8" stroke="#b56c80" stroke-width="4"/>
 <circle cx="80" cy="60" r="40" fill="#f3bdca" stroke="#b56c80" stroke-width="4"/>
 <circle cx="80" cy="76" r="30" fill="#f7cfd8"/>
 <g fill="#fff5f7"><circle cx="62" cy="54" r="4"/><circle cx="96" cy="64" r="4"/><circle cx="78" cy="40" r="4"/><circle cx="50" cy="84" r="3.5"/><circle cx="108" cy="88" r="3.5"/></g>
</svg>
""",
    )

    save_svg(
        "environment/decorations/bush_green.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="84" height="64" viewBox="0 0 84 64">
 <ellipse cx="42" cy="52" rx="34" ry="9" fill="#354d38" opacity="0.2"/>
 <circle cx="26" cy="36" r="18" fill="#5b8b53" stroke="#3e643a" stroke-width="3.5"/>
 <circle cx="58" cy="36" r="18" fill="#5b8b53" stroke="#3e643a" stroke-width="3.5"/>
 <circle cx="42" cy="26" r="21" fill="#6ea062" stroke="#3e643a" stroke-width="3.5"/>
 <circle cx="38" cy="20" r="10" fill="#85b776" opacity="0.6"/>
</svg>
""",
    )

    save_svg(
        "environment/decorations/bush_flowering.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="84" height="64" viewBox="0 0 84 64">
 <ellipse cx="42" cy="52" rx="34" ry="9" fill="#354d38" opacity="0.2"/>
 <circle cx="26" cy="36" r="18" fill="#5b8b53" stroke="#3e643a" stroke-width="3.5"/>
 <circle cx="58" cy="36" r="18" fill="#5b8b53" stroke="#3e643a" stroke-width="3.5"/>
 <circle cx="42" cy="26" r="21" fill="#6ea062" stroke="#3e643a" stroke-width="3.5"/>
 <g fill="#f7c6cf"><circle cx="24" cy="32" r="5"/><circle cx="42" cy="20" r="5.5"/><circle cx="58" cy="34" r="5"/><circle cx="46" cy="38" r="4.5"/></g>
 <g fill="#f6d15d"><circle cx="24" cy="32" r="2"/><circle cx="42" cy="20" r="2.2"/><circle cx="58" cy="34" r="2"/></g>
</svg>
""",
    )

    save_svg(
        "environment/decorations/rock_mossy.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="76" height="58" viewBox="0 0 76 58">
 <ellipse cx="38" cy="48" rx="30" ry="8" fill="#354d38" opacity="0.22"/>
 <path d="M12 44 Q14 18 38 16 Q62 18 64 44 Q38 50 12 44 Z" fill="#9ca298" stroke="#61685e" stroke-width="3.5"/>
 <path d="M22 22 Q36 16 48 22 Q40 28 24 27 Z" fill="#6e995d"/>
</svg>
""",
    )

    save_svg(
        "environment/fences/fence_h.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="48" viewBox="0 0 128 48">
 <rect x="8" y="18" width="112" height="7" rx="2" fill="#b48554" stroke="#684830" stroke-width="2.5"/>
 <rect x="8" y="30" width="112" height="7" rx="2" fill="#9e7144" stroke="#684830" stroke-width="2.5"/>
 <rect x="12" y="8" width="12" height="36" rx="3" fill="#c69560" stroke="#684830" stroke-width="3"/>
 <rect x="58" y="8" width="12" height="36" rx="3" fill="#c69560" stroke="#684830" stroke-width="3"/>
 <rect x="104" y="8" width="12" height="36" rx="3" fill="#c69560" stroke="#684830" stroke-width="3"/>
</svg>
""",
    )

    save_svg(
        "environment/decorations/festival_arch.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="180" height="160" viewBox="0 0 180 160">
 <rect x="26" y="42" width="14" height="110" rx="4" fill="#94653f" stroke="#543822" stroke-width="3.5"/>
 <rect x="140" y="42" width="14" height="110" rx="4" fill="#94653f" stroke="#543822" stroke-width="3.5"/>
 <path d="M20 56 Q90 4 160 56" fill="none" stroke="#a67449" stroke-width="14" stroke-linecap="round"/>
 <path d="M20 56 Q90 4 160 56" fill="none" stroke="#5b8e57" stroke-width="8" stroke-dasharray="10 8" stroke-linecap="round"/>
 <circle cx="48" cy="36" r="7" fill="#f6c756"/><circle cx="90" cy="20" r="8" fill="#ea788d"/><circle cx="132" cy="36" r="7" fill="#f6c756"/>
 <circle cx="33" cy="68" r="6" fill="#ffe28a"/><circle cx="147" cy="68" r="6" fill="#ffe28a"/>
</svg>
""",
    )


def generate_beds_and_crops() -> None:
    # Raised timber garden beds (top-down 3/4, clean rectangular footprint matching collision)
    save_svg(
        "environment/soil/soil_plot.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="144" height="96" viewBox="0 0 144 96">
 <rect x="8" y="14" width="128" height="74" rx="10" fill="#324732" opacity="0.22"/>
 <!-- Timber frame -->
 <rect x="8" y="10" width="128" height="74" rx="9" fill="#b4804d" stroke="#5f4029" stroke-width="4"/>
 <rect x="15" y="17" width="114" height="60" rx="5" fill="#775239" stroke="#563a27" stroke-width="2.5"/>
 <!-- Tilled soil furrows -->
 <g stroke="#5b3d29" stroke-width="5" stroke-linecap="round">
  <line x1="26" y1="30" x2="118" y2="30"/>
  <line x1="26" y1="47" x2="118" y2="47"/>
  <line x1="26" y1="64" x2="118" y2="64"/>
 </g>
 <g stroke="#966c4e" stroke-width="2" stroke-linecap="round" opacity="0.6">
  <line x1="28" y1="28" x2="116" y2="28"/>
  <line x1="28" y1="45" x2="116" y2="45"/>
  <line x1="28" y1="62" x2="116" y2="62"/>
 </g>
 <circle cx="14" cy="16" r="2.2" fill="#e5c58e"/><circle cx="130" cy="16" r="2.2" fill="#e5c58e"/>
 <circle cx="14" cy="78" r="2.2" fill="#e5c58e"/><circle cx="130" cy="78" r="2.2" fill="#e5c58e"/>
</svg>
""",
    )

    save_svg(
        "environment/soil/soil_plot_watered.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="144" height="96" viewBox="0 0 144 96">
 <rect x="8" y="14" width="128" height="74" rx="10" fill="#324732" opacity="0.24"/>
 <rect x="8" y="10" width="128" height="74" rx="9" fill="#a27041" stroke="#523723" stroke-width="4"/>
 <rect x="15" y="17" width="114" height="60" rx="5" fill="#4f3627" stroke="#3b271c" stroke-width="2.5"/>
 <g stroke="#3c281c" stroke-width="5" stroke-linecap="round">
  <line x1="26" y1="30" x2="118" y2="30"/>
  <line x1="26" y1="47" x2="118" y2="47"/>
  <line x1="26" y1="64" x2="118" y2="64"/>
 </g>
 <!-- Subtle moisture shimmer -->
 <g stroke="#8bc8d4" stroke-width="2.2" stroke-linecap="round" opacity="0.55">
  <line x1="34" y1="34" x2="54" y2="34"/><line x1="88" y1="51" x2="110" y2="51"/>
 </g>
</svg>
""",
    )

    # Distinct crop growth stages 1..4 (shared early stages + crop-specific stage 4 & 5 & harvest)
    save_svg(
        "crops/stages/stage_1_seed.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
 <g fill="#61422c" stroke="#472f1e" stroke-width="2">
  <ellipse cx="32" cy="64" rx="10" ry="5"/><ellipse cx="64" cy="62" rx="10" ry="5"/><ellipse cx="48" cy="70" rx="11" ry="5.5"/>
 </g>
 <g fill="#dfc082" stroke="#8c6c3b" stroke-width="1.8">
  <ellipse cx="32" cy="61" rx="4" ry="2.5"/><ellipse cx="64" cy="59" rx="4" ry="2.5"/><ellipse cx="48" cy="67" rx="4.5" ry="2.8"/>
 </g>
</svg>
""",
    )

    save_svg(
        "crops/stages/stage_2_sprout.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
 <g stroke="#446d3d" stroke-width="3" stroke-linecap="round">
  <path d="M36 68 V52"/><path d="M60 66 V50"/>
 </g>
 <g fill="#82bd66" stroke="#446d3d" stroke-width="2.5">
  <ellipse cx="30" cy="51" rx="7" ry="4" transform="rotate(-25 30 51)"/>
  <ellipse cx="42" cy="51" rx="7" ry="4" transform="rotate(25 42 51)"/>
  <ellipse cx="54" cy="49" rx="7" ry="4" transform="rotate(-25 54 49)"/>
  <ellipse cx="66" cy="49" rx="7" ry="4" transform="rotate(25 66 49)"/>
 </g>
</svg>
""",
    )

    save_svg(
        "crops/stages/stage_3_growing.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
 <g fill="#5e9a50" stroke="#3c6638" stroke-width="3" stroke-linejoin="round">
  <path d="M48 70 Q32 50 24 38 Q38 36 48 52 Z"/>
  <path d="M48 70 Q64 50 72 38 Q58 36 48 52 Z"/>
  <path d="M48 70 Q40 42 48 26 Q56 42 48 70 Z"/>
 </g>
 <path d="M48 72 V34" stroke="#3c6638" stroke-width="2.5" stroke-linecap="round"/>
</svg>
""",
    )

    # Mature flowering/budding stage 4 per crop group
    save_svg(
        "crops/stages/stage_4_mature_veg.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
 <g fill="#549048" stroke="#355e32" stroke-width="3" stroke-linejoin="round">
  <path d="M48 74 Q26 54 18 36 Q38 34 48 54 Z"/>
  <path d="M48 74 Q70 54 78 36 Q58 34 48 54 Z"/>
  <path d="M48 74 Q34 44 42 22 Q54 36 48 74 Z"/>
  <path d="M48 74 Q62 44 54 22 Q42 36 48 74 Z"/>
 </g>
 <circle cx="38" cy="48" r="4" fill="#9cd37c"/><circle cx="58" cy="46" r="4" fill="#9cd37c"/>
</svg>
""",
    )

    save_svg(
        "crops/stages/stage_4_mature_flower.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
 <path d="M48 74 V28" stroke="#3e6d39" stroke-width="4" stroke-linecap="round"/>
 <g fill="#619d53" stroke="#396334" stroke-width="2.8">
  <ellipse cx="36" cy="54" rx="12" ry="6" transform="rotate(-25 36 54)"/>
  <ellipse cx="60" cy="50" rx="12" ry="6" transform="rotate(25 60 50)"/>
 </g>
 <circle cx="48" cy="24" r="9" fill="#8fb86a" stroke="#3e6d39" stroke-width="3"/>
</svg>
""",
    )

    # Seed Packet Icons (distinct stable identifiers!)
    seed_specs = [
        ("carrot_seed", "#ee8942", "#5ea352", "circle"),
        ("tomato_seed", "#dc544a", "#5ea352", "circle"),
        ("potato_seed", "#c1925a", "#85623d", "oval"),
        ("strawberry_seed", "#df4f62", "#5aa154", "berry"),
        ("sunflower_seed", "#efc143", "#704d34", "flower"),
        ("rose_seed", "#df7088", "#4d8553", "flower"),
    ]
    for sid, primary, accent, shape in seed_specs:
        emblem = f'<circle cx="40" cy="45" r="11" fill="{primary}" stroke="#593e29" stroke-width="2.5"/>'
        if shape == "oval":
            emblem = f'<ellipse cx="40" cy="46" rx="13" ry="9" fill="{primary}" stroke="#593e29" stroke-width="2.5"/>'
        elif shape == "flower":
            emblem = (
                f'<circle cx="40" cy="45" r="12" fill="{primary}" stroke="#593e29" stroke-width="2.5"/>'
                f'<circle cx="40" cy="45" r="5" fill="{accent}"/>'
            )
        elif shape == "berry":
            emblem = (
                f'<path d="M30 40 Q40 32 50 40 Q48 56 40 58 Q32 56 30 40 Z" fill="{primary}" stroke="#593e29" stroke-width="2.5"/>'
                f'<path d="M34 38 L40 34 L46 38" fill="none" stroke="{accent}" stroke-width="3"/>'
            )
        save_svg(
            f"crops/seeds/{sid}.svg",
            f"""
<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80" viewBox="0 0 80 80">
 <rect x="16" y="10" width="48" height="60" rx="7" fill="#f3e2be" stroke="#705239" stroke-width="3.5"/>
 <rect x="16" y="10" width="48" height="14" rx="5" fill="{primary}" stroke="#705239" stroke-width="3"/>
 <rect x="23" y="29" width="34" height="33" rx="5" fill="#fbf4e2"/>
 {emblem}
 <circle cx="35" cy="17" r="2" fill="#fff7e2"/><circle cx="45" cy="17" r="2" fill="#fff7e2"/>
</svg>
""",
        )


def _character_svg(
    shirt: str,
    shirt_edge: str,
    apron: str,
    apron_edge: str,
    hair: str,
    hair_edge: str,
    hat: str | None,
    hat_edge: str | None,
    skin: str = "#f3c59e",
    skin_edge: str = "#c58a66",
    pants: str = "#5e4c3f",
    pose: str = "front",
    step: int = 0,
    beard: bool = False,
    prop: str = "",
) -> str:
    # Clean proportions, NO forehead band, expressive eyes above warm smile!
    leg_l = 0 if step == 0 else (-4 if step == 1 else 4)
    leg_r = 0 if step == 0 else (4 if step == 1 else -4)
    arm_l = 0 if step == 0 else (3 if step == 1 else -3)
    arm_r = 0 if step == 0 else (-3 if step == 1 else 3)

    if pose == "back":
        face_block = f"""
         <ellipse cx="48" cy="36" rx="18" ry="18" fill="{hair}" stroke="{hair_edge}" stroke-width="3.5"/>
        """
    elif pose == "side":
        face_block = f"""
         <ellipse cx="50" cy="36" rx="16" ry="17" fill="{skin}" stroke="{skin_edge}" stroke-width="3"/>
         <path d="M33 36 Q33 17 52 17 Q65 18 65 29 Q54 24 44 33 Q42 42 36 44 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="3"/>
         <circle cx="57" cy="35" r="2.5" fill="#3a2a22"/>
         <path d="M56 43 Q60 44 63 42" fill="none" stroke="#b06558" stroke-width="2.2" stroke-linecap="round"/>
        """
    else:
        beard_svg = f'<path d="M35 42 Q48 58 61 42 Q56 56 48 58 Q40 56 35 42 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="2.5"/>' if beard else ""
        face_block = f"""
         <ellipse cx="48" cy="37" rx="17" ry="17" fill="{skin}" stroke="{skin_edge}" stroke-width="3"/>
         <!-- Hair crown & natural side bangs (never across eyes!) -->
         <path d="M30 34 Q31 15 48 15 Q65 15 66 34 Q59 25 48 25 Q37 25 30 34 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="3" stroke-linejoin="round"/>
         <!-- Expressive eyes & warm cheeks -->
         <circle cx="42" cy="36" r="2.7" fill="#3a2a22"/><circle cx="54" cy="36" r="2.7" fill="#3a2a22"/>
         <circle cx="41.2" cy="35" r="0.9" fill="#ffffff"/><circle cx="53.2" cy="35" r="0.9" fill="#ffffff"/>
         <ellipse cx="37" cy="41" rx="3" ry="1.6" fill="#eb9b8e" opacity="0.55"/>
         <ellipse cx="59" cy="41" rx="3" ry="1.6" fill="#eb9b8e" opacity="0.55"/>
         <path d="M44 43 Q48 47 52 43" fill="none" stroke="#ab6056" stroke-width="2.2" stroke-linecap="round"/>
         {beard_svg}
        """

    hat_svg = ""
    if hat:
        hat_svg = f"""
         <ellipse cx="48" cy="21" rx="26" ry="7" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
         <path d="M33 20 Q35 6 48 6 Q61 6 63 20 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
         <path d="M34 18 Q48 21 62 18" fill="none" stroke="{apron}" stroke-width="3"/>
        """

    extra_prop = ""
    if prop == "water":
        extra_prop = """
         <g transform="translate(64,66)">
          <rect x="0" y="6" width="18" height="14" rx="4" fill="#5998b4" stroke="#355f73" stroke-width="2.5"/>
          <path d="M18 11 L28 4" stroke="#5998b4" stroke-width="4" stroke-linecap="round"/>
          <circle cx="30" cy="14" r="2.5" fill="#9de2f2"/><circle cx="27" cy="20" r="2" fill="#9de2f2"/>
         </g>
        """
    elif prop == "plant":
        extra_prop = """
         <g transform="translate(64,72)">
          <path d="M0 10 L14 2" stroke="#7d583a" stroke-width="3" stroke-linecap="round"/>
          <path d="M12 4 L22 -2 L18 8 Z" fill="#a8b4bc" stroke="#5b6670" stroke-width="2"/>
         </g>
        """
    elif prop == "harvest":
        extra_prop = """
         <g transform="translate(28,68)">
          <rect x="0" y="6" width="40" height="16" rx="5" fill="#c7935b" stroke="#6c492b" stroke-width="2.5"/>
          <circle cx="12" cy="5" r="5" fill="#e98748"/><circle cx="22" cy="4" r="5" fill="#dc564c"/><circle cx="30" cy="6" r="5" fill="#77b15e"/>
         </g>
        """
    elif prop == "flower":
        extra_prop = """
         <g transform="translate(68,66)">
          <line x1="6" y1="8" x2="6" y2="24" stroke="#4f8048" stroke-width="3"/>
          <circle cx="6" cy="6" r="6" fill="#f3c552" stroke="#b68734" stroke-width="2"/>
         </g>
        """
    elif prop == "staff":
        extra_prop = '<line x1="74" y1="54" x2="74" y2="114" stroke="#7d593d" stroke-width="4.5" stroke-linecap="round"/><circle cx="74" cy="52" r="4.5" fill="#dfb76c"/>'

    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="128" viewBox="0 0 96 128">
 <ellipse cx="48" cy="116" rx="22" ry="6.5" fill="#2e4634" opacity="0.22"/>
 <!-- Legs & boots -->
 <rect x="34" y="{88 + leg_l}" width="11" height="24" rx="5" fill="{pants}" stroke="#3e3128" stroke-width="3"/>
 <rect x="51" y="{88 + leg_r}" width="11" height="24" rx="5" fill="{pants}" stroke="#3e3128" stroke-width="3"/>
 <ellipse cx="39" cy="{113 + leg_l}" rx="7.5" ry="4.5" fill="#634330" stroke="#3e281c" stroke-width="2.5"/>
 <ellipse cx="57" cy="{113 + leg_r}" rx="7.5" ry="4.5" fill="#634330" stroke="#3e281c" stroke-width="2.5"/>
 <!-- Arms -->
 <path d="M29 60 L20 {78 + arm_l}" stroke="{skin}" stroke-width="8" stroke-linecap="round"/>
 <path d="M29 60 L20 {78 + arm_l}" stroke="{skin_edge}" stroke-width="8" stroke-linecap="round" opacity="0.2"/>
 <path d="M67 60 L76 {78 + arm_r}" stroke="{skin}" stroke-width="8" stroke-linecap="round"/>
 <!-- Torso & Gardening Apron -->
 <path d="M28 58 Q30 48 48 48 Q66 48 68 58 L71 92 Q48 98 25 92 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.5" stroke-linejoin="round"/>
 <path d="M35 55 H61 L64 91 Q48 95 32 91 Z" fill="{apron}" stroke="{apron_edge}" stroke-width="2.5"/>
 {face_block}
 {hat_svg}
 {extra_prop}
</svg>
"""


def generate_characters() -> None:
    # Player (all directions + walk cycles + tool actions)
    p = dict(shirt="#648e6c", shirt_edge="#3e5e46", apron="#dfb46e", apron_edge="#9a723c", hair="#6c4936", hair_edge="#493022", hat="#ebd08a", hat_edge="#a88047")
    save_svg("characters/player/player.svg", _character_svg(**p, pose="front", step=0))
    save_svg("characters/player/player_walk_front.svg", _character_svg(**p, pose="front", step=1))
    save_svg("characters/player/player_walk_front_2.svg", _character_svg(**p, pose="front", step=2))
    save_svg("characters/player/player_back.svg", _character_svg(**p, pose="back", step=0))
    save_svg("characters/player/player_walk_back.svg", _character_svg(**p, pose="back", step=1))
    save_svg("characters/player/player_walk_back_2.svg", _character_svg(**p, pose="back", step=2))
    save_svg("characters/player/player_side.svg", _character_svg(**p, pose="side", step=0))
    save_svg("characters/player/player_walk_side.svg", _character_svg(**p, pose="side", step=1))
    save_svg("characters/player/player_walk_side_2.svg", _character_svg(**p, pose="side", step=2))
    save_svg("characters/player/player_plant.svg", _character_svg(**p, pose="front", step=1, prop="plant"))
    save_svg("characters/player/player_water.svg", _character_svg(**p, pose="front", step=0, prop="water"))
    save_svg("characters/player/player_harvest.svg", _character_svg(**p, pose="front", step=0, prop="harvest"))

    # NPCs with distinct outfits, hats, hair, props + walk step
    rowan = dict(shirt="#7d6e96", shirt_edge="#544869", apron="#e6d6b5", apron_edge="#a69577", hair="#dfdbd2", hair_edge="#99948b", hat=None, hat_edge=None, beard=True, prop="staff")
    save_svg("characters/villagers/elder_rowan.svg", _character_svg(**rowan, pose="front", step=0))
    save_svg("characters/villagers/elder_rowan_walk.svg", _character_svg(**rowan, pose="front", step=1))

    tessa = dict(shirt="#6d9c92", shirt_edge="#466c65", apron="#f2dec0", apron_edge="#ad946e", hair="#a8684c", hair_edge="#704431", hat="#e7c67e", hat_edge="#a8874b", prop="flower")
    save_svg("characters/villagers/tessa_flower_seller.svg", _character_svg(**tessa, pose="front", step=0))
    save_svg("characters/villagers/tessa_walk.svg", _character_svg(**tessa, pose="front", step=1))

    eli = dict(shirt="#537872", shirt_edge="#37544f", apron="#cfad73", apron_edge="#8c7146", hair="#6a4c39", hair_edge="#483326", hat="#c59c5b", hat_edge="#856537")
    save_svg("characters/villagers/farmer_eli.svg", _character_svg(**eli, pose="front", step=0))
    save_svg("characters/villagers/farmer_eli_walk.svg", _character_svg(**eli, pose="front", step=1))

    mara = dict(shirt="#799e7c", shirt_edge="#4e6d52", apron="#da8b73", apron_edge="#965a49", hair="#7b503e", hair_edge="#54362a", hat="#cd7a63", hat_edge="#8c4e3e")
    save_svg("characters/villagers/mara.svg", _character_svg(**mara, pose="front", step=0))
    save_svg("characters/villagers/mara_walk.svg", _character_svg(**mara, pose="front", step=1))

    # Grandpa portrait
    save_svg("characters/grandfather/grandfather.svg", _character_svg(shirt="#688464", shirt_edge="#465c44", apron="#e5cfa2", apron_edge="#9c865b", hair="#e4e0d8", hair_edge="#9e998e", hat="#d8b878", hat_edge="#947844", beard=True, pose="front"))


def generate_interiors_and_icons() -> None:
    items = {
        "bed.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="128" viewBox="0 0 96 128"><rect x="10" y="10" width="76" height="108" rx="10" fill="#8b5a3c" stroke="#513422" stroke-width="4"/><rect x="16" y="16" width="64" height="26" rx="6" fill="#f7eed8" stroke="#b9ad95" stroke-width="2.5"/><rect x="16" y="46" width="64" height="64" rx="6" fill="#6b9676" stroke="#486b51" stroke-width="3"/><path d="M18 58 H78" stroke="#a6cbb0" stroke-width="5"/></svg>',
        "wardrobe.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="84" height="104" viewBox="0 0 84 104"><rect x="8" y="8" width="68" height="88" rx="6" fill="#9a6844" stroke="#533723" stroke-width="4"/><line x1="42" y1="12" x2="42" y2="92" stroke="#533723" stroke-width="3"/><circle cx="35" cy="52" r="3" fill="#eed184"/><circle cx="49" cy="52" r="3" fill="#eed184"/></svg>',
        "chest.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="76" height="62" viewBox="0 0 76 62"><rect x="8" y="12" width="60" height="42" rx="6" fill="#a87043" stroke="#523621" stroke-width="3.5"/><line x1="8" y1="28" x2="68" y2="28" stroke="#523621" stroke-width="3"/><rect x="32" y="23" width="12" height="12" rx="3" fill="#eed07a" stroke="#765c29" stroke-width="2"/></svg>',
        "desk_journal.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="108" height="72" viewBox="0 0 108 72"><rect x="8" y="10" width="92" height="52" rx="6" fill="#a87549" stroke="#573b24" stroke-width="4"/><rect x="34" y="20" width="38" height="28" rx="3" fill="#f6ebd2" stroke="#7c5b3e" stroke-width="2.5"/><line x1="53" y1="20" x2="53" y2="48" stroke="#9e7f61" stroke-width="2"/><circle cx="84" cy="24" r="7" fill="#ffe188" stroke="#856934" stroke-width="2"/></svg>',
        "photo_frame.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="56" viewBox="0 0 64 56"><rect x="8" y="8" width="48" height="40" rx="5" fill="#b4804c" stroke="#5e4027" stroke-width="3.5"/><rect x="14" y="14" width="36" height="28" rx="2" fill="#d9e4d4"/><circle cx="26" cy="26" r="5" fill="#e5b88f"/><circle cx="38" cy="27" r="4.5" fill="#d6a57c"/></svg>',
        "bookshelf.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="104" height="84" viewBox="0 0 104 84"><rect x="8" y="8" width="88" height="68" rx="5" fill="#8b5b3b" stroke="#4f3321" stroke-width="4"/><rect x="14" y="15" width="76" height="22" fill="#5e3e28"/><rect x="14" y="45" width="76" height="22" fill="#5e3e28"/><rect x="18" y="18" width="10" height="18" fill="#c96b59"/><rect x="30" y="18" width="10" height="18" fill="#6b9670"/><rect x="42" y="18" width="10" height="18" fill="#e3bd62"/><rect x="20" y="48" width="12" height="18" fill="#6889a6"/><rect x="35" y="48" width="10" height="18" fill="#d48966"/></svg>',
        "sofa.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="72" viewBox="0 0 128 72"><rect x="10" y="12" width="108" height="48" rx="12" fill="#7c9c78" stroke="#486145" stroke-width="4"/><rect x="20" y="26" width="88" height="28" rx="8" fill="#95b790"/></svg>',
        "table_wood.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="72" viewBox="0 0 96 72"><rect x="10" y="12" width="76" height="48" rx="10" fill="#be8a58" stroke="#644429" stroke-width="4"/><ellipse cx="48" cy="36" rx="14" ry="9" fill="#efe2c4"/></svg>',
        "fireplace.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="112" height="84" viewBox="0 0 112 84"><rect x="10" y="10" width="92" height="64" rx="6" fill="#9a8f82" stroke="#524c44" stroke-width="4"/><path d="M34 74 V38 Q56 26 78 38 V74 Z" fill="#3b312a"/><path d="M46 72 Q56 44 66 72 Z" fill="#f39a48"/><path d="M51 72 Q56 54 61 72 Z" fill="#ffe179"/></svg>',
        "kitchen_counter.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="144" height="68" viewBox="0 0 144 68"><rect x="6" y="10" width="132" height="48" rx="6" fill="#d7be95" stroke="#6b5038" stroke-width="4"/><rect x="16" y="18" width="38" height="32" rx="4" fill="#4f5459" stroke="#2d3033" stroke-width="2.5"/><circle cx="27" cy="28" r="5" fill="#e87e45"/><circle cx="43" cy="28" r="5" fill="#6f757a"/><rect x="92" y="18" width="34" height="28" rx="4" fill="#9dc2c8" stroke="#536e73" stroke-width="2.5"/></svg>',
        "potting_bench.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="68" viewBox="0 0 128 68"><rect x="8" y="12" width="112" height="44" rx="6" fill="#b48453" stroke="#5f4228" stroke-width="4"/><circle cx="32" cy="32" r="10" fill="#c87353"/><circle cx="32" cy="30" r="6" fill="#5e9b54"/><circle cx="66" cy="32" r="10" fill="#c87353"/><circle cx="66" cy="30" r="6" fill="#e8b848"/><rect x="88" y="20" width="22" height="24" rx="4" fill="#77533b"/></svg>',
        "water_barrel.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="68" viewBox="0 0 64 68"><ellipse cx="32" cy="56" rx="22" ry="7" fill="#354d38" opacity="0.22"/><rect x="12" y="12" width="40" height="44" rx="8" fill="#9c6b42" stroke="#553922" stroke-width="3.5"/><ellipse cx="32" cy="18" rx="16" ry="7" fill="#5eb6c8" stroke="#3c7785" stroke-width="2.5"/></svg>',
        "tool_rack.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="64" viewBox="0 0 96 64"><rect x="8" y="10" width="80" height="44" rx="5" fill="#9e7044" stroke="#533923" stroke-width="3.5"/><line x1="26" y1="16" x2="26" y2="48" stroke="#dfd4be" stroke-width="4"/><line x1="48" y1="16" x2="48" y2="48" stroke="#6398b0" stroke-width="4"/><line x1="70" y1="16" x2="70" y2="48" stroke="#6d9c5a" stroke-width="4"/></svg>',
        "shop_counter.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="150" height="68" viewBox="0 0 150 68"><rect x="8" y="12" width="134" height="44" rx="6" fill="#be8956" stroke="#5f4027" stroke-width="4"/><rect x="20" y="20" width="28" height="24" rx="4" fill="#e6cf98"/><circle cx="72" cy="32" r="9" fill="#e88346"/><circle cx="94" cy="32" r="9" fill="#dc574c"/><circle cx="116" cy="32" r="9" fill="#e8be4c"/></svg>',
        "rug.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="180" height="120" viewBox="0 0 180 120"><rect x="8" y="8" width="164" height="104" rx="14" fill="#d9a679" stroke="#9e6d47" stroke-width="4"/><rect x="20" y="20" width="140" height="80" rx="8" fill="#e8c89e" stroke="#b9835b" stroke-width="3"/></svg>',
    }
    for name, svg in items.items():
        save_svg(f"environment/interiors/{name}", svg)

    # Extra icons
    icons = {
        "soup.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><ellipse cx="32" cy="38" rx="22" ry="12" fill="#f3e6cb" stroke="#755a42" stroke-width="3.5"/><ellipse cx="32" cy="36" rx="17" ry="8" fill="#eb8a44"/><circle cx="28" cy="35" r="2.5" fill="#74a85a"/><circle cx="38" cy="37" r="2.5" fill="#fff2cf"/></svg>',
        "jam.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="18" y="20" width="28" height="32" rx="6" fill="#d94e62" stroke="#63333b" stroke-width="3.5"/><rect x="16" y="13" width="32" height="9" rx="3" fill="#f4dfba" stroke="#765a40" stroke-width="3"/><rect x="23" y="30" width="18" height="12" rx="2" fill="#fbf2db"/></svg>',
        "salad.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><path d="M12 34 Q32 54 52 34 Z" fill="#efe2c4" stroke="#755a42" stroke-width="3.5"/><circle cx="24" cy="30" r="8" fill="#6da65a"/><circle cx="38" cy="29" r="8" fill="#82ba6c"/><circle cx="31" cy="27" r="5" fill="#dc574b"/></svg>',
        "tea.svg": '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="16" y="26" width="28" height="22" rx="6" fill="#f7eed8" stroke="#6b5642" stroke-width="3.5"/><path d="M44 30 Q52 30 52 36 Q52 42 44 42" fill="none" stroke="#6b5642" stroke-width="3.5"/><ellipse cx="30" cy="28" rx="11" ry="4" fill="#df7b8e"/></svg>',
    }
    for name, svg in icons.items():
        save_svg(f"ui/icons/{name}", svg)


def generate_menu_panorama() -> None:
    save_svg(
        "backgrounds/menu_village.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720" viewBox="0 0 1280 720">
 <defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="#a8c9be"/>
   <stop offset="0.55" stop-color="#d5e5c8"/>
   <stop offset="1" stop-color="#f5e9c7"/>
  </linearGradient>
 </defs>
 <rect width="1280" height="720" fill="url(#sky)"/>
 <!-- Warm morning sun -->
 <circle cx="1010" cy="140" r="68" fill="#f4df9b" opacity="0.85"/>
 <circle cx="1010" cy="140" r="95" fill="#f4df9b" opacity="0.25"/>
 <!-- Rolling hills -->
 <path d="M0 440 Q320 300 660 400 T1280 370 V720 H0 Z" fill="#9ec08d"/>
 <path d="M0 500 Q380 410 760 480 T1280 450 V720 H0 Z" fill="#82a973"/>
 <path d="M0 575 Q440 520 880 570 T1280 545 V720 H0 Z" fill="#688f5c"/>
 <!-- Shimmering stream in valley -->
 <path d="M0 530 Q360 495 720 535 T1280 515" fill="none" stroke="#68bdcb" stroke-width="28" opacity="0.8"/>
 <path d="M0 528 Q360 493 720 533 T1280 513" fill="none" stroke="#aee8eb" stroke-width="8" opacity="0.65"/>
 <!-- Left cozy cottage -->
 <g transform="translate(110,280)">
  <path d="M35 80 L110 26 L185 80 V165 H35 Z" fill="#f2deb5" stroke="#6c4d38" stroke-width="5"/>
  <path d="M22 82 L110 14 L198 82" fill="none" stroke="#b96d54" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <rect x="94" y="108" width="32" height="57" rx="4" fill="#84563a" stroke="#533624" stroke-width="3.5"/>
  <rect x="52" y="104" width="26" height="26" rx="3" fill="#9bc2bd" stroke="#6c4d38" stroke-width="3"/>
  <rect x="142" y="104" width="26" height="26" rx="3" fill="#9bc2bd" stroke="#6c4d38" stroke-width="3"/>
 </g>
 <!-- Right greenhouse -->
 <g transform="translate(930,305)">
  <path d="M26 76 L105 22 L184 76 V152 H26 Z" fill="#cde8d9" stroke="#516853" stroke-width="5"/>
  <path d="M16 78 L105 14 L194 78" fill="none" stroke="#6b846b" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>
  <line x1="105" y1="24" x2="105" y2="152" stroke="#516853" stroke-width="4"/>
  <rect x="88" y="102" width="34" height="50" rx="3" fill="#7c563d"/>
 </g>
 <!-- Foreground trees & blossoms -->
 <g fill="#5b8756" stroke="#3c5e3a" stroke-width="4">
  <circle cx="95" cy="450" r="56"/><circle cx="155" cy="465" r="46"/>
  <circle cx="1145" cy="470" r="58"/><circle cx="1205" cy="450" r="48"/>
 </g>
 <g fill="#fff2d6">
  <circle cx="220" cy="610" r="6"/><circle cx="270" cy="635" r="6"/><circle cx="980" cy="620" r="6"/><circle cx="1050" cy="642" r="6"/>
 </g>
</svg>
""",
    )


def main() -> None:
    generate_grounds_and_paths()
    generate_creek_and_bridge()
    generate_buildings()
    generate_trees_and_props()
    generate_beds_and_crops()
    generate_characters()
    generate_interiors_and_icons()
    generate_menu_panorama()
    print("Generated all SVG assets successfully.")


if __name__ == "__main__":
    main()
