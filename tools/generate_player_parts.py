"""Generate modular, original SVG body parts and tool props for the Player rig."""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PARTS_DIR = ROOT / "assets" / "characters" / "player" / "parts"


def save_svg(name: str, content: str) -> None:
    target = PARTS_DIR / name
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(content.strip() + "\n", encoding="utf-8")


def generate_body_parts() -> None:
    # Colors matching Garden of Memories cozy palette
    skin = "#f3c59e"
    skin_edge = "#c58a66"
    skin_shadow = "#e2ad84"
    shirt = "#648e6c"
    shirt_edge = "#3e5e46"
    shirt_hi = "#7ba682"
    apron = "#dfb46e"
    apron_edge = "#9a723c"
    apron_hi = "#edd096"
    hair = "#6c4936"
    hair_edge = "#493022"
    hair_hi = "#855b44"
    hat = "#ebd08a"
    hat_edge = "#a88047"
    hat_band = "#c88652"
    pants = "#5e4c3f"
    pants_edge = "#3e3128"
    boot = "#6b4733"
    boot_edge = "#3e281c"

    # Ground shadow (56x20, center 28,10)
    save_svg(
        "shadow.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="56" height="20" viewBox="0 0 56 20">
 <ellipse cx="28" cy="10" rx="22" ry="7" fill="#2e4634" opacity="0.24"/>
</svg>
""",
    )

    # ---------------- TORSOS (64x64, center 32,32) ----------------
    save_svg(
        "torso_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Shirt -->
 <path d="M12 18 Q14 8 32 8 Q50 8 52 18 L55 50 Q32 56 9 50 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.5" stroke-linejoin="round"/>
 <!-- Collar -->
 <path d="M23 9 Q32 17 41 9" fill="none" stroke="{shirt_edge}" stroke-width="3" stroke-linecap="round"/>
 <path d="M25 10 Q32 15 39 10" fill="{shirt_hi}" opacity="0.45"/>
 <!-- Apron straps & bib -->
 <path d="M20 11 L21 22 M44 11 L43 22" stroke="{apron_edge}" stroke-width="4.5" stroke-linecap="round"/>
 <path d="M20 11 L21 22 M44 11 L43 22" stroke="{apron}" stroke-width="2.5" stroke-linecap="round"/>
 <path d="M18 20 H46 L49 50 Q32 54 15 50 Z" fill="{apron}" stroke="{apron_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <!-- Apron pocket -->
 <path d="M24 34 H40 V43 Q32 46 24 43 Z" fill="{apron_hi}" stroke="{apron_edge}" stroke-width="2" stroke-linejoin="round"/>
 <line x1="17" y1="29" x2="47" y2="29" stroke="{apron_edge}" stroke-width="2" opacity="0.5"/>
</svg>
""",
    )

    save_svg(
        "torso_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Back of shirt -->
 <path d="M12 18 Q14 8 32 8 Q50 8 52 18 L55 50 Q32 56 9 50 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.5" stroke-linejoin="round"/>
 <path d="M22 10 Q32 14 42 10" fill="none" stroke="{shirt_edge}" stroke-width="2.5" stroke-linecap="round"/>
 <!-- Crossed apron straps on back -->
 <path d="M20 11 L44 31 M44 11 L20 31" stroke="{apron_edge}" stroke-width="4.5" stroke-linecap="round"/>
 <path d="M20 11 L44 31 M44 11 L20 31" stroke="{apron}" stroke-width="2.5" stroke-linecap="round"/>
 <!-- Waist apron band & bow -->
 <path d="M12 31 Q32 34 52 31" fill="none" stroke="{apron_edge}" stroke-width="5" stroke-linecap="round"/>
 <path d="M12 31 Q32 34 52 31" fill="none" stroke="{apron}" stroke-width="2.8" stroke-linecap="round"/>
 <path d="M32 33 L25 40 M32 33 L39 40" stroke="{apron_edge}" stroke-width="4" stroke-linecap="round"/>
 <path d="M32 33 L25 40 M32 33 L39 40" stroke="{apron}" stroke-width="2.2" stroke-linecap="round"/>
 <circle cx="32" cy="33" r="3.5" fill="{apron}" stroke="{apron_edge}" stroke-width="2"/>
</svg>
""",
    )

    # True Side-Profile Torso (facing RIGHT!)
    save_svg(
        "torso_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Narrow side-profile torso (back on left, chest on right) -->
 <path d="M21 17 Q22 8 33 8 Q44 9 45 20 L46 49 Q33 54 19 49 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.5" stroke-linejoin="round"/>
 <!-- Subtle back-shoulder highlight -->
 <path d="M24 14 Q23 28 23 44" fill="none" stroke="{shirt_hi}" stroke-width="2.5" stroke-linecap="round" opacity="0.4"/>
 <!-- Side apron front panel (on right/chest side) & waist tie -->
 <path d="M31 19 Q41 19 45 22 L46 49 Q37 52 29 50 Z" fill="{apron}" stroke="{apron_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M33 10 L35 20" stroke="{apron_edge}" stroke-width="4" stroke-linecap="round"/>
 <path d="M33 10 L35 20" stroke="{apron}" stroke-width="2.2" stroke-linecap="round"/>
 <!-- Waist wrap strap to back -->
 <path d="M20 31 Q28 33 36 32" fill="none" stroke="{apron_edge}" stroke-width="4.5" stroke-linecap="round"/>
 <path d="M20 31 Q28 33 36 32" fill="none" stroke="{apron}" stroke-width="2.5" stroke-linecap="round"/>
 <!-- Side pocket -->
 <path d="M35 35 H44 V43 Q39 45 35 43 Z" fill="{apron_hi}" stroke="{apron_edge}" stroke-width="1.8"/>
</svg>
""",
    )

    # ---------------- HEADS (64x64, neck pivot at 32,52 -> Sprite offset (0, -20)) ----------------
    save_svg(
        "head_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Ears -->
 <circle cx="15" cy="36" r="4" fill="{skin}" stroke="{skin_edge}" stroke-width="2.5"/>
 <circle cx="49" cy="36" r="4" fill="{skin}" stroke="{skin_edge}" stroke-width="2.5"/>
 <!-- Neck -->
 <rect x="27" y="47" width="10" height="8" rx="3" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.2"/>
 <!-- Head -->
 <ellipse cx="32" cy="34" rx="17" ry="17" fill="{skin}" stroke="{skin_edge}" stroke-width="3"/>
 <!-- Hair crown & soft side bangs -->
 <path d="M14 31 Q15 12 32 12 Q49 12 50 31 Q43 22 32 22 Q21 22 14 31 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="3" stroke-linejoin="round"/>
 <path d="M20 19 Q32 15 44 19" fill="none" stroke="{hair_hi}" stroke-width="2.2" stroke-linecap="round" opacity="0.6"/>
 <!-- Eyes with catchlights -->
 <circle cx="26" cy="34" r="2.7" fill="#3a2a22"/><circle cx="38" cy="34" r="2.7" fill="#3a2a22"/>
 <circle cx="25.2" cy="33" r="0.9" fill="#ffffff"/><circle cx="37.2" cy="33" r="0.9" fill="#ffffff"/>
 <!-- Warm rosy cheeks & gentle smile -->
 <ellipse cx="21" cy="39" rx="3.2" ry="1.7" fill="#eb9b8e" opacity="0.58"/>
 <ellipse cx="43" cy="39" rx="3.2" ry="1.7" fill="#eb9b8e" opacity="0.58"/>
 <path d="M28 41 Q32 45 36 41" fill="none" stroke="#ab6056" stroke-width="2.2" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "head_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Ears peeking -->
 <circle cx="15" cy="36" r="3.8" fill="{skin}" stroke="{skin_edge}" stroke-width="2.5"/>
 <circle cx="49" cy="36" r="3.8" fill="{skin}" stroke="{skin_edge}" stroke-width="2.5"/>
 <!-- Neck -->
 <rect x="27" y="47" width="10" height="8" rx="3" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.2"/>
 <!-- Full back hair -->
 <ellipse cx="32" cy="33" rx="18" ry="18" fill="{hair}" stroke="{hair_edge}" stroke-width="3.2"/>
 <path d="M21 25 Q32 21 43 25 M23 35 Q32 32 41 35" fill="none" stroke="{hair_hi}" stroke-width="2.2" stroke-linecap="round" opacity="0.5"/>
 <path d="M23 47 Q32 51 41 47" fill="none" stroke="{hair_edge}" stroke-width="2.5" stroke-linecap="round"/>
</svg>
""",
    )

    # True Side-Profile Head (facing RIGHT!)
    save_svg(
        "head_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- Neck -->
 <rect x="27" y="47" width="10" height="8" rx="3" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.2"/>
 <!-- Profile head with subtle nose curve on right -->
 <path d="M18 33 Q18 16 34 16 Q47 16 48 29 Q51 33 49 36 Q48 45 41 49 Q34 52 26 49 Q18 44 18 33 Z" fill="{skin}" stroke="{skin_edge}" stroke-width="3" stroke-linejoin="round"/>
 <!-- Back & side hair -->
 <path d="M16 34 Q15 14 34 14 Q47 14 47 25 Q38 21 31 28 Q29 39 24 46 Q17 43 16 34 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="3" stroke-linejoin="round"/>
 <path d="M21 21 Q30 16 40 20" fill="none" stroke="{hair_hi}" stroke-width="2" stroke-linecap="round" opacity="0.55"/>
 <!-- Ear -->
 <circle cx="25" cy="36" r="3.8" fill="{skin}" stroke="{skin_edge}" stroke-width="2.2"/>
 <!-- Profile eye looking RIGHT -->
 <circle cx="41" cy="32" r="2.6" fill="#3a2a22"/>
 <circle cx="41.8" cy="31.2" r="0.9" fill="#ffffff"/>
 <!-- Cheek & profile smile -->
 <ellipse cx="37" cy="38" rx="3" ry="1.6" fill="#eb9b8e" opacity="0.55"/>
 <path d="M41 42 Q44 43 46 41" fill="none" stroke="#ab6056" stroke-width="2.1" stroke-linecap="round"/>
</svg>
""",
    )

    # ---------------- HATS (72x44, brim base at 36,30 -> Sprite offset (0, -8)) ----------------
    save_svg(
        "hat_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <ellipse cx="36" cy="28" rx="28" ry="7.5" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M20 26 Q22 10 36 10 Q50 10 52 26 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M21 23 Q36 27 51 23" fill="none" stroke="{hat_band}" stroke-width="3.5" stroke-linecap="round"/>
 <!-- Small cozy sprout accent -->
 <path d="M22 21 Q16 14 21 12 Q25 14 22 21 Z" fill="#6ca45c" stroke="#3f6938" stroke-width="1.6"/>
</svg>
""",
    )

    save_svg(
        "hat_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <ellipse cx="36" cy="28" rx="28" ry="7.5" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M20 26 Q22 10 36 10 Q50 10 52 26 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M21 23 Q36 27 51 23" fill="none" stroke="{hat_band}" stroke-width="3.5" stroke-linecap="round"/>
 <path d="M36 25 L31 33 M36 25 L41 33" stroke="{hat_band}" stroke-width="3" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "hat_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <!-- Side profile brim angled slightly forward right -->
 <ellipse cx="37" cy="28" rx="26" ry="7" transform="rotate(4 37 28)" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M21 26 Q23 10 36 10 Q49 10 51 26 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="3"/>
 <path d="M22 23 Q36 26 50 24" fill="none" stroke="{hat_band}" stroke-width="3.5" stroke-linecap="round"/>
 <path d="M32 22 Q29 14 34 13 Q37 16 32 22 Z" fill="#6ca45c" stroke="#3f6938" stroke-width="1.6"/>
</svg>
""",
    )

    # ---------------- LEGS & BOOTS (32x40, hip pivot at 16,8 -> Sprite offset (0, 12)) ----------------
    save_svg(
        "leg_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <rect x="10" y="4" width="12" height="26" rx="5.5" fill="{pants}" stroke="{pants_edge}" stroke-width="3"/>
 <path d="M10 22 H22" stroke="{pants_edge}" stroke-width="2" opacity="0.6"/>
 <ellipse cx="16" cy="31" rx="8.2" ry="5" fill="{boot}" stroke="{boot_edge}" stroke-width="2.6"/>
</svg>
""",
    )

    save_svg(
        "leg_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <rect x="10" y="4" width="12" height="26" rx="5.5" fill="{pants}" stroke="{pants_edge}" stroke-width="3"/>
 <ellipse cx="16" cy="31" rx="8" ry="4.8" fill="{boot}" stroke="{boot_edge}" stroke-width="2.6"/>
</svg>
""",
    )

    # True Side-Profile Leg & Boot (toe pointing RIGHT!)
    save_svg(
        "leg_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <rect x="10" y="4" width="11.5" height="26" rx="5.2" fill="{pants}" stroke="{pants_edge}" stroke-width="3"/>
 <!-- Boot with toe extending right -->
 <path d="M9 28 H21 Q27 28 27 32.5 Q27 36 18 36 H10 Q8 36 8 32 Z" fill="{boot}" stroke="{boot_edge}" stroke-width="2.6" stroke-linejoin="round"/>
</svg>
""",
    )

    # ---------------- ARMS & HANDS (28x44, shoulder pivot at 14,10 -> Sprite offset (0, 12), HandSocket at (0, 24)) ----------------
    save_svg(
        "arm_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <!-- Forearm & hand -->
 <path d="M14 14 L14 33" stroke="{skin_edge}" stroke-width="11" stroke-linecap="round"/>
 <path d="M14 14 L14 33" stroke="{skin}" stroke-width="7.2" stroke-linecap="round"/>
 <!-- Short puffed sleeve -->
 <rect x="8.5" y="4" width="11" height="14" rx="5.2" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.8"/>
</svg>
""",
    )

    save_svg(
        "arm_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <path d="M14 14 L14 33" stroke="{skin_edge}" stroke-width="11" stroke-linecap="round"/>
 <path d="M14 14 L14 33" stroke="{skin_shadow}" stroke-width="7.2" stroke-linecap="round"/>
 <rect x="8.5" y="4" width="11" height="14" rx="5.2" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.8"/>
</svg>
""",
    )

    save_svg(
        "arm_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <path d="M13 14 Q14 24 16 33" fill="none" stroke="{skin_edge}" stroke-width="11" stroke-linecap="round"/>
 <path d="M13 14 Q14 24 16 33" fill="none" stroke="{skin}" stroke-width="7.2" stroke-linecap="round"/>
 <!-- Rolled sleeve -->
 <rect x="8" y="4" width="11.5" height="14" rx="5.2" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.8"/>
</svg>
""",
    )


def generate_action_props() -> None:
    # Held props designed cleanly around grip center (24, 24) in 48x48 or 64x64 SVGs
    save_svg(
        "prop_shovel.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <g transform="rotate(35 32 32)">
  <rect x="29" y="6" width="6" height="36" rx="3" fill="#8b623c" stroke="#533720" stroke-width="2.4"/>
  <rect x="24" y="4" width="16" height="5" rx="2.5" fill="#6f4d2e" stroke="#472f1b" stroke-width="2"/>
  <path d="M23 40 H41 L39 54 Q32 60 25 54 Z" fill="#b7c4c9" stroke="#526068" stroke-width="2.6" stroke-linejoin="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_rake.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <g transform="rotate(35 32 32)">
  <rect x="29.5" y="6" width="5" height="40" rx="2.5" fill="#8b623c" stroke="#533720" stroke-width="2.2"/>
  <path d="M18 46 H46" stroke="#6d787e" stroke-width="4" stroke-linecap="round"/>
  <path d="M20 46 V55 M26 46 V55 M32 46 V55 M38 46 V55 M44 46 V55" stroke="#545e64" stroke-width="2.5" stroke-linecap="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_trowel.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <g transform="rotate(40 24 24)">
  <rect x="21" y="8" width="6" height="16" rx="3" fill="#8d623b" stroke="#533720" stroke-width="2.2"/>
  <path d="M17 24 H31 L24 41 Z" fill="#bac6cb" stroke="#526068" stroke-width="2.4" stroke-linejoin="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_watering_can.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="56" height="56" viewBox="0 0 56 56">
 <!-- Handle -->
 <path d="M14 26 Q8 16 20 14 Q28 14 28 22" fill="none" stroke="#355f73" stroke-width="3.5" stroke-linecap="round"/>
 <!-- Spout pointing right -->
 <path d="M32 28 L46 18" stroke="#5998b4" stroke-width="5.5" stroke-linecap="round"/>
 <path d="M32 28 L46 18" stroke="#355f73" stroke-width="5.5" stroke-linecap="round" opacity="0.22"/>
 <ellipse cx="47" cy="17" rx="3" ry="5" transform="rotate(-35 47 17)" fill="#89bfd4" stroke="#355f73" stroke-width="2"/>
 <!-- Can body -->
 <rect x="14" y="22" width="21" height="18" rx="5" fill="#5998b4" stroke="#355f73" stroke-width="2.8"/>
 <ellipse cx="24.5" cy="23" rx="7" ry="2.6" fill="#82bfd6" stroke="#355f73" stroke-width="2"/>
</svg>
""",
    )

    save_svg(
        "prop_fertilizer_bag.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M14 14 Q24 10 34 14 L36 38 Q24 41 12 38 Z" fill="#d6bd88" stroke="#7d613b" stroke-width="2.6" stroke-linejoin="round"/>
 <path d="M17 12 L24 15 L31 12" fill="none" stroke="#7d613b" stroke-width="2.4" stroke-linecap="round"/>
 <circle cx="24" cy="27" r="6" fill="#6e9e5b" stroke="#456938" stroke-width="1.8"/>
</svg>
""",
    )

    save_svg(
        "prop_harvest_basket.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="60" height="48" viewBox="0 0 60 48">
 <!-- Handle -->
 <path d="M14 20 Q30 4 46 20" fill="none" stroke="#7d5430" stroke-width="3.6" stroke-linecap="round"/>
 <!-- Basket body -->
 <path d="M10 20 H50 L45 40 Q30 44 15 40 Z" fill="#c9935b" stroke="#6c492b" stroke-width="2.8" stroke-linejoin="round"/>
 <line x1="12" y1="27" x2="48" y2="27" stroke="#8c5f36" stroke-width="2.2"/>
 <line x1="14" y1="34" x2="46" y2="34" stroke="#8c5f36" stroke-width="2.2"/>
</svg>
""",
    )

    save_svg(
        "prop_harvest_basket_full.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="60" height="48" viewBox="0 0 60 48">
 <path d="M14 20 Q30 4 46 20" fill="none" stroke="#7d5430" stroke-width="3.6" stroke-linecap="round"/>
 <!-- Fresh produce inside -->
 <circle cx="21" cy="18" r="6" fill="#e98748" stroke="#995224" stroke-width="1.8"/>
 <circle cx="31" cy="16" r="6.5" fill="#dc564c" stroke="#8a2e27" stroke-width="1.8"/>
 <circle cx="39" cy="18" r="5.5" fill="#77b15e" stroke="#456e35" stroke-width="1.8"/>
 <!-- Basket body -->
 <path d="M10 20 H50 L45 40 Q30 44 15 40 Z" fill="#c9935b" stroke="#6c492b" stroke-width="2.8" stroke-linejoin="round"/>
 <line x1="12" y1="27" x2="48" y2="27" stroke="#8c5f36" stroke-width="2.2"/>
 <line x1="14" y1="34" x2="46" y2="34" stroke="#8c5f36" stroke-width="2.2"/>
</svg>
""",
    )

    save_svg(
        "prop_plant_pot.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M14 18 H34 L31 38 Q24 41 17 38 Z" fill="#b46a4d" stroke="#723f2c" stroke-width="2.5" stroke-linejoin="round"/>
 <rect x="12" y="13" width="24" height="6" rx="2.5" fill="#c97d5b" stroke="#723f2c" stroke-width="2.4"/>
</svg>
""",
    )

    save_svg(
        "prop_keepsake.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40">
 <path d="M20 7 L24 16 L34 17 L26 23 L29 33 L20 27 L11 33 L14 23 L6 17 L16 16 Z" fill="#f5d36b" stroke="#9e7627" stroke-width="2.2" stroke-linejoin="round"/>
</svg>
""",
    )

    save_svg(
        "prop_gloves.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44">
 <path d="M14 24 V14 Q14 10 18 10 Q21 10 21 14 V22 Q23 11 26 11 Q29 11 29 15 V23 Q31 15 33 16 Q35 17 34 22 L32 32 Q22 36 14 32 Z" fill="#6ca064" stroke="#3c6238" stroke-width="2.4" stroke-linejoin="round"/>
 <rect x="13" y="29" width="20" height="6" rx="2.5" fill="#c9935b" stroke="#6c492b" stroke-width="2"/>
</svg>
""",
    )

    save_svg(
        "prop_water_bucket_empty.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M14 18 Q24 6 34 18" fill="none" stroke="#6e787e" stroke-width="2.8" stroke-linecap="round"/>
 <path d="M13 18 H35 L32 38 Q24 41 16 38 Z" fill="#b4804d" stroke="#5f4029" stroke-width="2.6" stroke-linejoin="round"/>
 <ellipse cx="24" cy="18" rx="11" ry="3.2" fill="#775239" stroke="#5f4029" stroke-width="2"/>
 <line x1="15" y1="26" x2="33" y2="26" stroke="#6e787e" stroke-width="2.4"/>
</svg>
""",
    )

    save_svg(
        "prop_water_bucket_full.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M14 18 Q24 6 34 18" fill="none" stroke="#6e787e" stroke-width="2.8" stroke-linecap="round"/>
 <path d="M13 18 H35 L32 38 Q24 41 16 38 Z" fill="#b4804d" stroke="#5f4029" stroke-width="2.6" stroke-linejoin="round"/>
 <ellipse cx="24" cy="18" rx="11" ry="3.4" fill="#63bfd1" stroke="#377787" stroke-width="2.2"/>
 <path d="M18 18 Q24 16 30 18" fill="none" stroke="#c8f4fa" stroke-width="1.8" stroke-linecap="round"/>
 <line x1="15" y1="26" x2="33" y2="26" stroke="#6e787e" stroke-width="2.4"/>
</svg>
""",
    )

    save_svg(
        "prop_wheelbarrow.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="52" viewBox="0 0 64 52">
 <path d="M10 18 L2 14 M10 24 L4 24" stroke="#7d5430" stroke-width="3.2" stroke-linecap="round"/>
 <path d="M12 16 H46 L40 32 H18 Z" fill="#c9935b" stroke="#6c492b" stroke-width="2.6" stroke-linejoin="round"/>
 <path d="M18 32 L14 42 M38 32 L46 38" stroke="#6c492b" stroke-width="3" stroke-linecap="round"/>
 <circle cx="48" cy="39" r="7" fill="#596463" stroke="#344344" stroke-width="2.4"/>
 <circle cx="48" cy="39" r="2.2" fill="#d9e0e0"/>
</svg>
""",
    )


def main() -> None:
    generate_body_parts()
    generate_action_props()
    print("Generated legacy player parts.")


if __name__ == "__main__":
    main()


# =====================================================================
#  PHASE 1 — CHARACTER ART REBUILD
#  Improved proportions (1:4 head-to-body), cleaner linework, richer
#  clothing (overalls + pocket + rolled sleeves), distinct back/side
#  heads, and hat brims that read correctly from every direction.
#  All parts keep the original 64x64 / 72x44 / 32x40 / 28x44 canvases
#  so the existing Player rig pivots stay valid.
# =====================================================================

def generate_v2_body_parts() -> None:
    skin = "#f6cba4"
    skin_edge = "#c1825c"
    skin_shadow = "#e3ab82"
    skin_hi = "#ffe0c2"
    shirt = "#6b9a76"
    shirt_edge = "#3a5742"
    shirt_hi = "#8fb99a"
    apron = "#e2b873"
    apron_edge = "#946b35"
    apron_hi = "#f2d69c"
    hair = "#6a4530"
    hair_edge = "#42291a"
    hair_hi = "#8d6247"
    hat = "#f0d894"
    hat_edge = "#a07a42"
    hat_hi = "#fbeab8"
    hat_band = "#c47a48"
    pants = "#4e5b6b"
    pants_edge = "#2e3742"
    pants_hi = "#6b7a8c"
    boot = "#6f4a33"
    boot_edge = "#3b2718"

    # ---------------- SHADOW ----------------
    save_svg(
        "shadow.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="56" height="20" viewBox="0 0 56 20">
 <ellipse cx="28" cy="10" rx="23" ry="7.4" fill="#223a28" opacity="0.30"/>
 <ellipse cx="28" cy="11" rx="14" ry="4.4" fill="#1b2f21" opacity="0.26"/>
</svg>
""",
    )

    # ---------------- TORSO FRONT ----------------
    # Rounded shoulders, tapered waist, bib overalls with brass buttons,
    # side seams, pocket and hem shading.
    save_svg(
        "torso_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- shirt underlayer visible at shoulders / sleeves -->
 <path d="M11 19 Q13 7 32 7 Q51 7 53 19 L55 49 Q32 55 9 49 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.4" stroke-linejoin="round"/>
 <path d="M14 16 Q22 12 32 12 Q42 12 50 16 L49 26 Q32 21 15 26 Z" fill="{shirt_hi}" opacity="0.55"/>
 <!-- collar -->
 <path d="M23 8 Q32 16 41 8" fill="none" stroke="{shirt_edge}" stroke-width="2.6" stroke-linecap="round"/>
 <!-- bib -->
 <path d="M20 18 H44 L47 50 Q32 54 17 50 Z" fill="{apron}" stroke="{apron_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <!-- bib highlight + stitching -->
 <path d="M23 21 H41 L42 33 Q32 36 22 33 Z" fill="{apron_hi}" opacity="0.65"/>
 <path d="M21 22 L22 47 M43 22 L42 47" stroke="{apron_edge}" stroke-width="1.3" stroke-dasharray="3 3" opacity="0.75"/>
 <!-- shoulder straps -->
 <path d="M20 18 L19 9 M44 18 L45 9" stroke="{apron_edge}" stroke-width="4.2" stroke-linecap="round"/>
 <path d="M20 18 L19 9 M44 18 L45 9" stroke="{apron}" stroke-width="2.4" stroke-linecap="round"/>
 <!-- brass buttons -->
 <circle cx="20.5" cy="20.5" r="1.9" fill="#f0c860" stroke="#8a6a25" stroke-width="1"/>
 <circle cx="43.5" cy="20.5" r="1.9" fill="#f0c860" stroke="#8a6a25" stroke-width="1"/>
 <!-- front pocket -->
 <path d="M25 36 H39 V44.5 Q32 47 25 44.5 Z" fill="{apron_hi}" stroke="{apron_edge}" stroke-width="1.9" stroke-linejoin="round"/>
 <path d="M25 36 H39" stroke="{apron_edge}" stroke-width="1.9" stroke-linecap="round"/>
 <!-- hem shading -->
 <path d="M17 48 Q32 52 47 48" fill="none" stroke="{apron_edge}" stroke-width="2" opacity="0.45"/>
</svg>
""",
    )

    # ---------------- TORSO BACK ----------------
    save_svg(
        "torso_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <path d="M11 19 Q13 7 32 7 Q51 7 53 19 L55 49 Q32 55 9 49 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.4" stroke-linejoin="round"/>
 <path d="M21 9 Q32 14 43 9" fill="none" stroke="{shirt_edge}" stroke-width="2.2" stroke-linecap="round"/>
 <!-- crossed straps -->
 <path d="M20 18 L44 33 M44 18 L20 33" stroke="{apron_edge}" stroke-width="4.2" stroke-linecap="round"/>
 <path d="M20 18 L44 33 M44 18 L20 33" stroke="{apron}" stroke-width="2.4" stroke-linecap="round"/>
 <!-- waistband -->
 <path d="M12 33 Q32 37 52 33" fill="none" stroke="{apron_edge}" stroke-width="4.6" stroke-linecap="round"/>
 <path d="M12 33 Q32 37 52 33" fill="none" stroke="{apron}" stroke-width="2.6" stroke-linecap="round"/>
 <!-- lower apron panel + bow -->
 <path d="M15 36 Q32 40 49 36 L47 50 Q32 54 17 50 Z" fill="{apron}" opacity="0.9"/>
 <path d="M32 37 L25 45 M32 37 L39 45" stroke="{apron_edge}" stroke-width="3.4" stroke-linecap="round"/>
 <path d="M32 37 L25 45 M32 37 L39 45" stroke="{apron}" stroke-width="1.8" stroke-linecap="round"/>
 <circle cx="32" cy="36.5" r="3" fill="{apron}" stroke="{apron_edge}" stroke-width="1.8"/>
 <!-- button dots -->
 <circle cx="20.5" cy="18.5" r="1.6" fill="#f0c860" stroke="#8a6a25" stroke-width="0.9"/>
 <circle cx="43.5" cy="18.5" r="1.6" fill="#f0c860" stroke="#8a6a25" stroke-width="0.9"/>
</svg>
""",
    )

    # ---------------- TORSO SIDE (facing right) ----------------
    save_svg(
        "torso_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <path d="M22 17 Q23 7 34 7 Q44 8 45 20 L46 49 Q34 54 20 49 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="3.4" stroke-linejoin="round"/>
 <path d="M25 14 Q24 28 24 44" fill="none" stroke="{shirt_hi}" stroke-width="2.4" stroke-linecap="round" opacity="0.5"/>
 <!-- apron front panel on chest side -->
 <path d="M32 18 Q41 18 45 22 L46 49 Q37 52 30 50 Z" fill="{apron}" stroke="{apron_edge}" stroke-width="2.7" stroke-linejoin="round"/>
 <path d="M33 9 L35 19" stroke="{apron_edge}" stroke-width="3.8" stroke-linecap="round"/>
 <path d="M33 9 L35 19" stroke="{apron}" stroke-width="2.1" stroke-linecap="round"/>
 <circle cx="34.5" cy="20.5" r="1.7" fill="#f0c860" stroke="#8a6a25" stroke-width="0.9"/>
 <!-- waist tie sweeping back -->
 <path d="M21 32 Q29 34 37 33" fill="none" stroke="{apron_edge}" stroke-width="4" stroke-linecap="round"/>
 <path d="M21 32 Q29 34 37 33" fill="none" stroke="{apron}" stroke-width="2.2" stroke-linecap="round"/>
 <!-- side pocket -->
 <path d="M35 35 H44 V44 Q39 46 35 44 Z" fill="{apron_hi}" stroke="{apron_edge}" stroke-width="1.7"/>
</svg>
""",
    )

    # ---------------- HEADS (64x64, neck at y=53) ----------------
    save_svg(
        "head_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <!-- ears -->
 <ellipse cx="15" cy="35" rx="4.2" ry="5" fill="{skin}" stroke="{skin_edge}" stroke-width="2.4"/>
 <ellipse cx="49" cy="35" rx="4.2" ry="5" fill="{skin}" stroke="{skin_edge}" stroke-width="2.4"/>
 <!-- neck -->
 <path d="M27 46 h10 v9 h-10 z" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.1" stroke-linejoin="round"/>
 <!-- face -->
 <path d="M32 11 Q48 11 48 30 Q48 44 40 49 Q32 53 24 49 Q16 44 16 30 Q16 11 32 11 Z" fill="{skin}" stroke="{skin_edge}" stroke-width="2.9" stroke-linejoin="round"/>
 <path d="M20 30 Q22 42 30 47" fill="none" stroke="{skin_hi}" stroke-width="2.2" stroke-linecap="round" opacity="0.55"/>
 <!-- hair: fringe with a soft side part -->
 <path d="M15 31 Q13 10 32 10 Q51 10 49 31 Q45 20 38 19 Q33 18 31 23 Q28 18 22 20 Q17 22 15 31 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M21 17 Q31 13 41 17" fill="none" stroke="{hair_hi}" stroke-width="2" stroke-linecap="round" opacity="0.7"/>
 <!-- brows -->
 <path d="M23 29 Q26 27.5 29 29" fill="none" stroke="{hair_edge}" stroke-width="1.8" stroke-linecap="round"/>
 <path d="M35 29 Q38 27.5 41 29" fill="none" stroke="{hair_edge}" stroke-width="1.8" stroke-linecap="round"/>
 <!-- eyes -->
 <ellipse cx="26" cy="33.5" rx="2.5" ry="3" fill="#33241d"/>
 <ellipse cx="38" cy="33.5" rx="2.5" ry="3" fill="#33241d"/>
 <circle cx="25.1" cy="32.4" r="1" fill="#ffffff"/><circle cx="37.1" cy="32.4" r="1" fill="#ffffff"/>
 <!-- blush + smile -->
 <ellipse cx="21.5" cy="39" rx="3.4" ry="1.8" fill="#ea9486" opacity="0.6"/>
 <ellipse cx="42.5" cy="39" rx="3.4" ry="1.8" fill="#ea9486" opacity="0.6"/>
 <path d="M28 41 Q32 44.6 36 41" fill="none" stroke="#a8574c" stroke-width="2" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "head_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <ellipse cx="15" cy="35" rx="4" ry="4.8" fill="{skin}" stroke="{skin_edge}" stroke-width="2.4"/>
 <ellipse cx="49" cy="35" rx="4" ry="4.8" fill="{skin}" stroke="{skin_edge}" stroke-width="2.4"/>
 <path d="M27 46 h10 v9 h-10 z" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.1" stroke-linejoin="round"/>
 <!-- back of head fully covered by hair -->
 <path d="M32 9 Q50 9 50 31 Q50 46 32 50 Q14 46 14 31 Q14 9 32 9 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="2.9" stroke-linejoin="round"/>
 <path d="M20 22 Q32 17 44 22 M19 31 Q32 27 45 31 M21 40 Q32 37 43 40" fill="none" stroke="{hair_hi}" stroke-width="2.1" stroke-linecap="round" opacity="0.6"/>
 <!-- nape strands -->
 <path d="M24 45 Q28 49 28 52 M40 45 Q36 49 36 52 M32 47 V52" fill="none" stroke="{hair_edge}" stroke-width="2" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "head_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <path d="M27 46 h10 v9 h-10 z" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.1" stroke-linejoin="round"/>
 <!-- profile: forehead, nose, lips, chin -->
 <path d="M19 30 Q19 12 34 12 Q46 12 47 25 L49 29 Q50 31 47.5 31.5 L46 32 Q47 35 45.5 37 Q47 40 44 43.5 Q40 50 33 51 Q24 50 20 43 Q18 37 19 30 Z" fill="{skin}" stroke="{skin_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <!-- hair mass with side sweep -->
 <path d="M16 33 Q14 10 33 10 Q47 10 47 20 Q43 24 36 22 Q28 21 25 27 Q23 38 22 46 Q17 42 16 33 Z" fill="{hair}" stroke="{hair_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M22 17 Q31 12 42 17" fill="none" stroke="{hair_hi}" stroke-width="2" stroke-linecap="round" opacity="0.65"/>
 <!-- ear with inner line -->
 <ellipse cx="27" cy="35" rx="3.4" ry="4.2" fill="{skin}" stroke="{skin_edge}" stroke-width="2.1"/>
 <path d="M27 33.5 Q28.5 35 27 36.6" fill="none" stroke="{skin_edge}" stroke-width="1.3" stroke-linecap="round"/>
 <!-- brow + eye looking right -->
 <path d="M36 29.5 Q39 28.4 42 29.4" fill="none" stroke="{hair_edge}" stroke-width="1.7" stroke-linecap="round"/>
 <ellipse cx="40" cy="33" rx="2.4" ry="2.9" fill="#33241d"/>
 <circle cx="40.9" cy="31.9" r="0.95" fill="#ffffff"/>
 <!-- blush + mouth -->
 <ellipse cx="35.5" cy="38" rx="3" ry="1.6" fill="#ea9486" opacity="0.55"/>
 <path d="M41.5 41 Q44 41.6 45.5 40.2" fill="none" stroke="#a8574c" stroke-width="1.9" stroke-linecap="round"/>
</svg>
""",
    )

    # ---------------- HATS (72x44) ----------------
    # Front: crown behind the brim edge, brim lip in front, chin strap hint.
    save_svg(
        "hat_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <path d="M21 27 Q22 8 36 8 Q50 8 51 27 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9" stroke-linejoin="round"/>
 <path d="M24 22 Q36 17 48 22" fill="none" stroke="{hat_hi}" stroke-width="3" stroke-linecap="round" opacity="0.8"/>
 <path d="M21 23 Q36 28 51 23" fill="none" stroke="{hat_band}" stroke-width="4.4" stroke-linecap="round"/>
 <path d="M36 23.5 L33 30 M36 23.5 L39 30" stroke="{hat_band}" stroke-width="2.6" stroke-linecap="round" opacity="0.9"/>
 <ellipse cx="36" cy="28" rx="27" ry="7.2" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9"/>
 <path d="M12 26.5 Q24 31 36 31.5 Q48 31 60 26.5" fill="none" stroke="{hat_hi}" stroke-width="2.2" stroke-linecap="round" opacity="0.75"/>
 <path d="M20 24 Q15 15 21 13 Q26 16 23 24 Z" fill="#74ad63" stroke="#3f6938" stroke-width="1.5"/>
</svg>
""",
    )

    save_svg(
        "hat_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <path d="M21 27 Q22 8 36 8 Q50 8 51 27 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9" stroke-linejoin="round"/>
 <path d="M24 22 Q36 17 48 22" fill="none" stroke="{hat_hi}" stroke-width="3" stroke-linecap="round" opacity="0.8"/>
 <path d="M21 23 Q36 28 51 23" fill="none" stroke="{hat_band}" stroke-width="4.4" stroke-linecap="round"/>
 <!-- back bow -->
 <path d="M36 24 L30 32 M36 24 L42 32" stroke="{hat_band}" stroke-width="3.2" stroke-linecap="round"/>
 <circle cx="36" cy="25.5" r="2.6" fill="{hat_band}" stroke="{hat_edge}" stroke-width="1.2"/>
 <ellipse cx="36" cy="28" rx="27" ry="7.2" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9"/>
 <path d="M14 30 Q24 34 36 34.6 Q48 34 58 30" fill="none" stroke="{hat_hi}" stroke-width="2.2" stroke-linecap="round" opacity="0.7"/>
</svg>
""",
    )

    save_svg(
        "hat_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="72" height="44" viewBox="0 0 72 44">
 <path d="M22 27 Q23 8 36 8 Q49 8 50 27 Z" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9" stroke-linejoin="round"/>
 <path d="M25 22 Q36 17 47 22" fill="none" stroke="{hat_hi}" stroke-width="3" stroke-linecap="round" opacity="0.8"/>
 <path d="M22 23 Q36 27 50 24" fill="none" stroke="{hat_band}" stroke-width="4.4" stroke-linecap="round"/>
 <ellipse cx="38" cy="28" rx="25" ry="6.8" transform="rotate(4 38 28)" fill="{hat}" stroke="{hat_edge}" stroke-width="2.9"/>
 <path d="M15 27 Q26 33 38 33.4 Q49 33 58 27" fill="none" stroke="{hat_hi}" stroke-width="2.1" stroke-linecap="round" opacity="0.7"/>
 <path d="M33 22 Q29 14 34 13 Q38 16 33 22 Z" fill="#74ad63" stroke="#3f6938" stroke-width="1.5"/>
</svg>
""",
    )

    # ---------------- LEGS & BOOTS (32x40) ----------------
    save_svg(
        "leg_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <path d="M10.5 4 H21.5 Q23 4 23 6 L22 25 H10 L9 6 Q9 4 10.5 4 Z" fill="{pants}" stroke="{pants_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M12 7 L12 21" stroke="{pants_hi}" stroke-width="2" stroke-linecap="round" opacity="0.6"/>
 <path d="M10 22 H22" stroke="{pants_edge}" stroke-width="1.8" opacity="0.7"/>
 <!-- boot -->
 <path d="M9.5 23 H22.5 L23 30 Q23 33 19.5 33 H12 Q9 33 9 30 Z" fill="{boot}" stroke="{boot_edge}" stroke-width="2.4" stroke-linejoin="round"/>
 <path d="M9.6 29.4 Q16 31.6 22.6 29.4" fill="none" stroke="#8c6244" stroke-width="1.8" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "leg_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <path d="M10.5 4 H21.5 Q23 4 23 6 L22 25 H10 L9 6 Q9 4 10.5 4 Z" fill="{pants}" stroke="{pants_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M10 22 H22" stroke="{pants_edge}" stroke-width="1.8" opacity="0.6"/>
 <path d="M9.5 23 H22.5 L23 30 Q23 33 19.5 33 H12 Q9 33 9 30 Z" fill="{boot}" stroke="{boot_edge}" stroke-width="2.4" stroke-linejoin="round"/>
 <path d="M13 26 H19" stroke="#8c6244" stroke-width="1.6" stroke-linecap="round" opacity="0.8"/>
</svg>
""",
    )

    save_svg(
        "leg_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="40" viewBox="0 0 32 40">
 <path d="M11 4 H21 Q22.5 4 22.5 6 L22 25 H10.5 L10 6 Q10 4 11 4 Z" fill="{pants}" stroke="{pants_edge}" stroke-width="2.8" stroke-linejoin="round"/>
 <!-- boot with forward toe -->
 <path d="M9.5 23 H22 Q26.5 23 26.5 27.5 Q26.5 31 22 32.5 Q16 33.5 11 32 Q8.8 30.6 9 28 Z" fill="{boot}" stroke="{boot_edge}" stroke-width="2.4" stroke-linejoin="round"/>
 <path d="M10 28.6 Q17 31 25 28.4" fill="none" stroke="#8c6244" stroke-width="1.7" stroke-linecap="round"/>
</svg>
""",
    )

    # ---------------- ARMS (28x44, shoulder at 14,10, hand at 14,33) ----------------
    save_svg(
        "arm_front.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <path d="M14 15 V32" stroke="{skin_edge}" stroke-width="9.6" stroke-linecap="round"/>
 <path d="M14 15 V32" stroke="{skin}" stroke-width="6.4" stroke-linecap="round"/>
 <!-- hand -->
 <circle cx="14" cy="34" r="4.4" fill="{skin}" stroke="{skin_edge}" stroke-width="2.1"/>
 <!-- rolled sleeve -->
 <path d="M9 4.5 H19 Q20.5 4.5 20.5 7 L20 13 Q20 15.5 17 15.5 H11 Q8.4 15.5 8.4 13 L8 7 Q8 4.5 9 4.5 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.6" stroke-linejoin="round"/>
 <path d="M8.8 12.2 H19.6" stroke="{shirt_edge}" stroke-width="2.2" stroke-linecap="round"/>
 <path d="M11 7 V11" stroke="{shirt_hi}" stroke-width="1.8" stroke-linecap="round" opacity="0.7"/>
</svg>
""",
    )

    save_svg(
        "arm_back.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <path d="M14 15 V32" stroke="{skin_edge}" stroke-width="9.6" stroke-linecap="round"/>
 <path d="M14 15 V32" stroke="{skin_shadow}" stroke-width="6.4" stroke-linecap="round"/>
 <circle cx="14" cy="34" r="4.4" fill="{skin_shadow}" stroke="{skin_edge}" stroke-width="2.1"/>
 <path d="M9 4.5 H19 Q20.5 4.5 20.5 7 L20 13 Q20 15.5 17 15.5 H11 Q8.4 15.5 8.4 13 L8 7 Q8 4.5 9 4.5 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.6" stroke-linejoin="round"/>
 <path d="M8.8 12.2 H19.6" stroke="{shirt_edge}" stroke-width="2.2" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "arm_side.svg",
        f"""
<svg xmlns="http://www.w3.org/2000/svg" width="28" height="44" viewBox="0 0 28 44">
 <path d="M13.6 15 Q14.2 24 15.6 32" fill="none" stroke="{skin_edge}" stroke-width="9.6" stroke-linecap="round"/>
 <path d="M13.6 15 Q14.2 24 15.6 32" fill="none" stroke="{skin}" stroke-width="6.4" stroke-linecap="round"/>
 <circle cx="16" cy="33.6" r="4.4" fill="{skin}" stroke="{skin_edge}" stroke-width="2.1"/>
 <path d="M9 4.5 H19 Q20.5 4.5 20.5 7 L20 13 Q20 15.5 17 15.5 H11 Q8.4 15.5 8.4 13 L8 7 Q8 4.5 9 4.5 Z" fill="{shirt}" stroke="{shirt_edge}" stroke-width="2.6" stroke-linejoin="round"/>
 <path d="M8.8 12.2 H19.6" stroke="{shirt_edge}" stroke-width="2.2" stroke-linecap="round"/>
 <path d="M11 7 V11" stroke="{shirt_hi}" stroke-width="1.8" stroke-linecap="round" opacity="0.7"/>
</svg>
""",
    )


def generate_v2_props() -> None:
    """Tool props re-drawn at higher craft, keeping each grip centre."""
    save_svg(
        "prop_shovel.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <g transform="rotate(35 32 32)">
  <rect x="29.4" y="5" width="5.2" height="37" rx="2.6" fill="#a1713f" stroke="#543720" stroke-width="2.2"/>
  <path d="M31 8.5 V36" stroke="#c1935d" stroke-width="1.6" stroke-linecap="round" opacity="0.8"/>
  <!-- D-grip -->
  <path d="M25 5 H39 Q40.5 5 40.5 7.4 Q40.5 11 36 11 H28 Q23.5 11 23.5 7.4 Q23.5 5 25 5 Z" fill="#6f4d2e" stroke="#402a18" stroke-width="2.2" stroke-linejoin="round"/>
  <!-- blade -->
  <path d="M23 39.5 H41 Q42 39.5 41.4 41 L39.6 52 Q32 59 24.6 52 L22.6 41 Q23 39.5 23 39.5 Z" fill="#c3ced3" stroke="#4a5960" stroke-width="2.4" stroke-linejoin="round"/>
  <path d="M26.5 42.6 Q29 48 27.6 53.6" fill="none" stroke="#eef4f6" stroke-width="2.4" stroke-linecap="round" opacity="0.85"/>
  <path d="M24 40.6 H40" stroke="#8d9ba2" stroke-width="1.6" stroke-linecap="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_rake.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
 <g transform="rotate(35 32 32)">
  <rect x="29.7" y="6" width="4.8" height="39" rx="2.4" fill="#a1713f" stroke="#543720" stroke-width="2.1"/>
  <path d="M31.1 9 V42" stroke="#c1935d" stroke-width="1.5" stroke-linecap="round" opacity="0.8"/>
  <!-- head bar -->
  <path d="M17 45 H47" stroke="#6d787e" stroke-width="4.6" stroke-linecap="round"/>
  <path d="M18 44 H46" stroke="#93a0a6" stroke-width="1.6" stroke-linecap="round"/>
  <!-- tines -->
  <path d="M19 46.5 V55 M24.6 46.5 V55 M30.2 46.5 V55 M35.8 46.5 V55 M41.4 46.5 V55 M46 46.5 V53" stroke="#4f595f" stroke-width="2.4" stroke-linecap="round"/>
  <path d="M17 43 H47" stroke="#8b623c" stroke-width="2" stroke-linecap="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_trowel.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <g transform="rotate(40 24 24)">
  <rect x="21.2" y="7" width="5.6" height="16" rx="2.8" fill="#a1713f" stroke="#543720" stroke-width="2"/>
  <path d="M22 9 V21" stroke="#c1935d" stroke-width="1.4" stroke-linecap="round" opacity="0.8"/>
  <path d="M18 23 H30 Q31 23 30.6 24.4 L26 40 Q24 42.5 22 40 L17.4 24.4 Q17 23 18 23 Z" fill="#c3ced3" stroke="#4a5960" stroke-width="2.2" stroke-linejoin="round"/>
  <path d="M21 26 Q22.5 33 21.6 38" fill="none" stroke="#eef4f6" stroke-width="2" stroke-linecap="round" opacity="0.85"/>
  <path d="M17.6 23.4 H30.4" stroke="#8d9ba2" stroke-width="1.5" stroke-linecap="round"/>
 </g>
</svg>
""",
    )

    save_svg(
        "prop_watering_can.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="56" height="56" viewBox="0 0 56 56">
 <!-- rear handle -->
 <path d="M15 25 Q8 15 20 12.5 Q28 12 29 21" fill="none" stroke="#2f5668" stroke-width="3.4" stroke-linecap="round"/>
 <!-- spout with rose -->
 <path d="M32 29 L46.5 17.5" stroke="#5a9ab6" stroke-width="5.2" stroke-linecap="round"/>
 <path d="M32 29 L46.5 17.5" stroke="#2f5668" stroke-width="2" stroke-linecap="round" opacity="0.35"/>
 <ellipse cx="47.5" cy="16.5" rx="3.4" ry="5.2" transform="rotate(-38 47.5 16.5)" fill="#9fd3e4" stroke="#2f5668" stroke-width="1.9"/>
 <path d="M45.4 14.6 l1.2 1 M47 13 l1.2 1 M48.6 11.6 l1.2 1" stroke="#2f5668" stroke-width="1" stroke-linecap="round"/>
 <!-- body -->
 <path d="M14 22.5 H35 Q37.5 22.5 37.5 25.5 L36.4 37 Q36 41 31 41 H18.5 Q14 41 13.4 37 L12.6 25.5 Q12.6 22.5 14 22.5 Z" fill="#5a9ab6" stroke="#2f5668" stroke-width="2.7" stroke-linejoin="round"/>
 <ellipse cx="25" cy="23" rx="8.4" ry="3" fill="#8cc8dd" stroke="#2f5668" stroke-width="2"/>
 <path d="M16 26 Q15.6 33 16.4 38.4" fill="none" stroke="#a5dced" stroke-width="2.4" stroke-linecap="round" opacity="0.85"/>
 <path d="M14.6 30.4 H35.6" stroke="#2f5668" stroke-width="1.4" opacity="0.35"/>
</svg>
""",
    )

    save_svg(
        "prop_fertilizer_bag.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M14.5 15 Q24 11 33.5 15 L35.5 37 Q24 40.5 12.5 37 Z" fill="#dbc79a" stroke="#7d613b" stroke-width="2.5" stroke-linejoin="round"/>
 <path d="M18 13.2 L24 16 L30 13.2" fill="none" stroke="#7d613b" stroke-width="2.2" stroke-linecap="round"/>
 <path d="M15.6 20 H33.2" stroke="#b39a6c" stroke-width="1.5" stroke-linecap="round"/>
 <!-- leaf emblem -->
 <circle cx="24" cy="27.5" r="6.6" fill="#7aa965" stroke="#43683a" stroke-width="1.7"/>
 <path d="M24 32 Q24 26 28 23 M24 28.6 Q22 26.4 20.4 26" fill="none" stroke="#e6f3d8" stroke-width="1.7" stroke-linecap="round"/>
 <path d="M30.5 34.5 H32 M33.5 34.5 H35" stroke="#7d613b" stroke-width="1.3" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "prop_harvest_basket.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="60" height="48" viewBox="0 0 60 48">
 <path d="M14 21 Q30 3 46 21" fill="none" stroke="#7d5430" stroke-width="3.4" stroke-linecap="round"/>
 <path d="M10.5 20 H49.5 L45.5 39.5 Q30 44 14.5 39.5 Z" fill="#d09a60" stroke="#6c492b" stroke-width="2.8" stroke-linejoin="round"/>
 <!-- woven ribs -->
 <path d="M12 26.5 H48 M13 33 H47" stroke="#8c5f36" stroke-width="2.1" stroke-linecap="round"/>
 <path d="M17 21.5 L19 41.6 M25 21.5 L25.6 42.6 M34 21.5 L34.4 42.6 M42 21.5 L41 41.6" stroke="#8c5f36" stroke-width="1.5" stroke-linecap="round" opacity="0.65"/>
 <path d="M11.5 21.5 H48.5" stroke="#a9743f" stroke-width="2.6" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "prop_harvest_basket_full.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="60" height="48" viewBox="0 0 60 48">
 <path d="M14 21 Q30 3 46 21" fill="none" stroke="#7d5430" stroke-width="3.4" stroke-linecap="round"/>
 <!-- produce -->
 <circle cx="20" cy="17" r="6" fill="#e98748" stroke="#995224" stroke-width="1.7"/>
 <path d="M20 11.4 q1.6-2 3.2-.4" fill="none" stroke="#4f7a37" stroke-width="1.6" stroke-linecap="round"/>
 <circle cx="30" cy="15.5" r="6.6" fill="#dc564c" stroke="#8a2e27" stroke-width="1.7"/>
 <path d="M28 9.6 q2-1.4 3.6.2" fill="none" stroke="#4f7a37" stroke-width="1.6" stroke-linecap="round"/>
 <ellipse cx="39" cy="17.5" rx="5.6" ry="5" fill="#7db762" stroke="#456e35" stroke-width="1.7"/>
 <path d="M36.4 14.4 q2.4-2 5.2 0 M36.4 17.4 q2.4-2 5.2 0 M36.4 20.4 q2.4-2 5.2 0" fill="none" stroke="#3f6830" stroke-width="1.1"/>
 <path d="M10.5 20 H49.5 L45.5 39.5 Q30 44 14.5 39.5 Z" fill="#d09a60" stroke="#6c492b" stroke-width="2.8" stroke-linejoin="round"/>
 <path d="M12 26.5 H48 M13 33 H47" stroke="#8c5f36" stroke-width="2.1" stroke-linecap="round"/>
 <path d="M11.5 21.5 H48.5" stroke="#a9743f" stroke-width="2.6" stroke-linecap="round"/>
</svg>
""",
    )

    save_svg(
        "prop_plant_pot.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
 <path d="M15 18 H33 L30.4 37 Q24 40 17.6 37 Z" fill="#b96c4d" stroke="#6f3d2b" stroke-width="2.4" stroke-linejoin="round"/>
 <path d="M18 21 Q17.6 30 19 35" fill="none" stroke="#d89074" stroke-width="2.2" stroke-linecap="round" opacity="0.8"/>
 <path d="M12.6 12.6 H35.4 Q37 12.6 37 14.4 L36.4 17.6 Q36.2 19.4 34.4 19.4 H13.6 Q11.8 19.4 11.6 17.6 L11 14.4 Q11 12.6 12.6 12.6 Z" fill="#cb8060" stroke="#6f3d2b" stroke-width="2.3" stroke-linejoin="round"/>
 <ellipse cx="24" cy="13.4" rx="10" ry="2.2" fill="#5d4433" stroke="#3d2c22" stroke-width="1.4"/>
</svg>
""",
    )

    save_svg(
        "prop_keepsake.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40">
 <path d="M20 6 L23.4 15.4 L33.5 16.2 L25.7 22.6 L28.3 32.6 L20 27 L11.7 32.6 L14.3 22.6 L6.5 16.2 L16.6 15.4 Z" fill="#f7d977" stroke="#96701f" stroke-width="2.1" stroke-linejoin="round"/>
 <path d="M20 10 L22.4 16 L28.6 16.6 L23.9 20.6" fill="none" stroke="#fff3c4" stroke-width="1.6" stroke-linecap="round" opacity="0.85"/>
</svg>
""",
    )

    save_svg(
        "prop_gloves.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44">
 <path d="M14 25 V14 Q14 10 17.6 10 Q20.4 10 20.6 13.6 V21 Q22.2 11 25.4 11 Q28.4 11 28.4 14.6 V22 Q30.6 14.6 32.8 15.4 Q35 16.4 33.8 21.6 L32 32 Q22 36.4 14 32 Z" fill="#6ca064" stroke="#3c6238" stroke-width="2.3" stroke-linejoin="round"/>
 <path d="M18 20 h5 M21.6 21.6 h4.4" stroke="#8fbf85" stroke-width="1.4" stroke-linecap="round"/>
 <path d="M13.4 29 H32.8 L32.4 34.6 Q23 38 14 34.6 Z" fill="#d09a60" stroke="#6c492b" stroke-width="1.9" stroke-linejoin="round"/>
</svg>
""",
    )

    # --- Water bucket states (held versions) ---
    bucket_body = """
 <path d="M13 17.6 H35 L32.4 38 Q24 41 15.6 38 Z" fill="#c08a52" stroke="#5f4029" stroke-width="2.5" stroke-linejoin="round"/>
 <path d="M17 20.5 Q16.4 30 18 36" fill="none" stroke="#dcae78" stroke-width="2.2" stroke-linecap="round" opacity="0.85"/>
 <path d="M20.4 21.4 H27.6" stroke="#8a6236" stroke-width="1.3" stroke-linecap="round" opacity="0.6"/>
"""
    bucket_bands = """
 <path d="M14.6 21 H33.4 M15.4 33.4 H32.6" stroke="#7e8188" stroke-width="2.2" stroke-linecap="round"/>
"""
    bucket_handle = """
 <path d="M14 17.6 Q24 4.4 34 17.6" fill="none" stroke="#6e787e" stroke-width="2.6" stroke-linecap="round"/>
 <path d="M14 17.6 Q24 6 34 17.6" fill="none" stroke="#a7b0b6" stroke-width="1.1" stroke-linecap="round" opacity="0.8"/>
"""
    save_svg(
        "prop_water_bucket_empty.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#3f2a1b" stroke="#5f4029" stroke-width="1.9"/>
{bucket_bands}
</svg>""",
    )
    save_svg(
        "prop_water_bucket_half.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#63bfd1" stroke="#377787" stroke-width="1.9"/>
 <path d="M16 18.4 Q24 22.4 32 18.4 V25 Q24 28.4 16 25 Z" fill="#5bb4c6" opacity="0.55"/>
 <path d="M18.4 18 Q24 15.8 29.6 18" fill="none" stroke="#d6f6fb" stroke-width="1.6" stroke-linecap="round"/>
{bucket_bands}
</svg>""",
    )
    save_svg(
        "prop_water_bucket_full.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#6ccade" stroke="#377787" stroke-width="1.9"/>
 <path d="M16 18.2 Q24 22 32 18.2 V28 Q24 31.6 16 28 Z" fill="#63b9cd" opacity="0.75"/>
 <path d="M18 18 Q24 15.4 30 18" fill="none" stroke="#e2fbff" stroke-width="1.7" stroke-linecap="round"/>
 <ellipse cx="27.6" cy="19.6" rx="2.2" ry="1" fill="#e2fbff" opacity="0.75"/>
{bucket_bands}
</svg>""",
    )

    # --- bucket states used by the standalone creek-dip sprite ---
    save_svg(
        "bucket_empty.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#3f2a1b" stroke="#5f4029" stroke-width="1.9"/>
{bucket_bands}
</svg>""",
    )
    save_svg(
        "bucket_half.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#63bfd1" stroke="#377787" stroke-width="1.9"/>
 <path d="M16 18.4 Q24 22.4 32 18.4 V25 Q24 28.4 16 25 Z" fill="#5bb4c6" opacity="0.55"/>
{bucket_bands}
</svg>""",
    )
    save_svg(
        "bucket_full.svg",
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
{bucket_handle}{bucket_body}
 <ellipse cx="24" cy="17.6" rx="11" ry="3.4" fill="#6ccade" stroke="#377787" stroke-width="1.9"/>
 <path d="M16 18.2 Q24 22 32 18.2 V28 Q24 31.6 16 28 Z" fill="#63b9cd" opacity="0.75"/>
 <path d="M18 18 Q24 15.4 30 18" fill="none" stroke="#e2fbff" stroke-width="1.7" stroke-linecap="round"/>
{bucket_bands}
</svg>""",
    )

    save_svg(
        "prop_wheelbarrow.svg",
        """
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="52" viewBox="0 0 64 52">
 <path d="M12 18 L3 13.4 M12 24 L4.6 22.4" stroke="#7d5430" stroke-width="3" stroke-linecap="round"/>
 <path d="M11.6 15.6 H45.6 L39.6 32 H17.6 Z" fill="#d09a60" stroke="#6c492b" stroke-width="2.5" stroke-linejoin="round"/>
 <path d="M14 20.6 H43.4 M15.6 26 H41.6" stroke="#8c5f36" stroke-width="1.6" stroke-linecap="round" opacity="0.7"/>
 <path d="M18 32 L13.6 42.4 M38.4 32 L46.4 38.4" stroke="#6c492b" stroke-width="2.9" stroke-linecap="round"/>
 <circle cx="48.6" cy="39" r="7.2" fill="#5b6664" stroke="#344344" stroke-width="2.3"/>
 <circle cx="48.6" cy="39" r="2.3" fill="#e2e9e9"/>
 <path d="M49 33.4 A6 6 0 0 1 54 38.6" fill="none" stroke="#8c9796" stroke-width="1.4" stroke-linecap="round"/>
</svg>
""",
    )


def main() -> None:
    generate_body_parts()
    generate_action_props()
    generate_v2_body_parts()
    generate_v2_props()
    print("Generated player body parts and props successfully.")


if __name__ == "__main__":
    generate_v2_body_parts()
    generate_v2_props()
    print("Generated improved player body parts and tool props.")
