"""Generate missing original crop and packet icons from the game's crop catalog."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA = json.loads((ROOT / "data/crops/crops.json").read_text(encoding="utf-8"))

# The first six crops already have hand-authored art. These remaining silhouettes
# are drawn to match their 96px, warm-outline garden style while staying distinct.
ART = {
    "watermelon": ("#4f8d53", """
      <path d="M19 51Q24 24 48 25Q73 24 78 51Q76 75 48 79Q22 76 19 51Z" fill="#64ad5f" stroke="#526f43" stroke-width="4"/>
      <path d="M32 29Q38 43 30 67M48 26Q55 43 48 76M64 29Q70 46 64 68" fill="none" stroke="#3e7748" stroke-width="4" stroke-linecap="round"/>
      <path d="M47 25Q40 15 33 17Q39 27 48 29Q55 15 66 17Q62 27 50 30" fill="#78a85a" stroke="#526f43" stroke-width="3"/>"""),
    "pineapple": ("#d9a83e", """
      <path d="M47 31Q37 13 31 8Q45 10 50 24Q50 9 61 5Q61 21 54 31Q69 13 74 16Q70 29 56 38" fill="#76a456" stroke="#526f43" stroke-width="3" stroke-linejoin="round"/>
      <path d="M35 32Q48 25 61 32L68 68Q49 82 30 68Z" fill="#e8b64d" stroke="#85613d" stroke-width="4"/>
      <path d="m35 39 25 22m-27-9 20 21m5-38L33 58m27 6L44 77" fill="none" stroke="#bf8138" stroke-width="3" stroke-linecap="round"/>
      <path d="m39 35 3 3m10-3 3 3m-16 8 3 3m16-3 3 3m-15 8 3 3m11-3 3 3" stroke="#f6d879" stroke-width="2" stroke-linecap="round"/>"""),
    "grapes": ("#7555a0", """
      <path d="M49 26Q42 19 35 22Q39 34 48 35Q55 24 66 27Q63 38 51 39" fill="#79a75b" stroke="#526f43" stroke-width="3"/>
      <path d="M48 30Q50 39 44 43" fill="none" stroke="#79573b" stroke-width="4" stroke-linecap="round"/>
      <g fill="#8061ae" stroke="#5d477e" stroke-width="3"><circle cx="34" cy="48" r="12"/><circle cx="51" cy="47" r="12"/><circle cx="67" cy="49" r="11"/><circle cx="42" cy="65" r="12"/><circle cx="59" cy="65" r="12"/><circle cx="51" cy="79" r="9"/></g>
      <g fill="#b9a1d6" opacity=".75"><circle cx="30" cy="44" r="3"/><circle cx="47" cy="43" r="3"/><circle cx="64" cy="45" r="3"/><circle cx="38" cy="61" r="3"/></g>"""),
    "blueberry": ("#596eaa", """
      <path d="M46 28Q36 16 27 20Q32 31 45 34Q54 19 68 23Q64 34 51 36" fill="#71975b" stroke="#526f43" stroke-width="3"/>
      <g fill="#617cb8" stroke="#465b8a" stroke-width="3"><circle cx="34" cy="53" r="16"/><circle cx="61" cy="49" r="16"/><circle cx="47" cy="71" r="16"/></g>
      <g fill="#d8e0f1" opacity=".85"><circle cx="29" cy="48" r="4"/><circle cx="56" cy="44" r="4"/><circle cx="42" cy="66" r="4"/></g>
      <path d="m34 55 4 2m21-8 4 2m-16 22 4 2" stroke="#394c79" stroke-width="3" stroke-linecap="round"/>"""),
    "raspberry": ("#bf4f70", """
      <path d="M46 34Q39 17 29 20Q33 33 45 38Q53 20 67 24Q62 37 50 40" fill="#78a457" stroke="#526f43" stroke-width="3"/>
      <g fill="#d85b79" stroke="#9e3f60" stroke-width="2.5"><circle cx="35" cy="46" r="9"/><circle cx="49" cy="44" r="9"/><circle cx="63" cy="48" r="9"/><circle cx="30" cy="60" r="9"/><circle cx="45" cy="59" r="10"/><circle cx="60" cy="62" r="9"/><circle cx="38" cy="74" r="9"/><circle cx="53" cy="75" r="9"/><circle cx="46" cy="86" r="7"/></g>
      <g fill="#ffc2c9"><circle cx="33" cy="43" r="2.5"/><circle cx="47" cy="41" r="2.5"/><circle cx="58" cy="59" r="2.5"/><circle cx="36" cy="71" r="2.5"/></g>"""),
    "banana": ("#edc84e", """
      <path d="M22 26Q29 32 37 29Q53 58 76 48Q71 70 51 74Q31 73 20 48Q17 38 22 26Z" fill="#f2d35b" stroke="#8d7140" stroke-width="4" stroke-linejoin="round"/>
      <path d="M24 29Q31 34 37 31M73 47l8-5m-4 12 6-2" fill="none" stroke="#80603a" stroke-width="4" stroke-linecap="round"/>
      <path d="M31 39Q42 61 63 64" fill="none" stroke="#ffe99a" stroke-width="4" stroke-linecap="round"/>"""),
    "mango": ("#e89549", """
      <path d="M47 23Q69 18 75 39Q82 63 59 78Q40 88 28 70Q17 52 27 36Q34 25 47 23Z" fill="#eea74e" stroke="#895b3c" stroke-width="4"/>
      <path d="M49 24Q47 15 54 10" fill="none" stroke="#79583c" stroke-width="4" stroke-linecap="round"/>
      <path d="M49 20Q60 8 72 13Q65 26 51 27" fill="#77a457" stroke="#526f43" stroke-width="3"/>
      <path d="M31 48Q34 36 44 32" fill="none" stroke="#ffd17a" stroke-width="4" stroke-linecap="round"/>"""),
    "apple": ("#cf4d4d", """
      <path d="M48 31Q37 21 27 31Q17 42 25 65Q31 83 46 78Q53 84 67 75Q79 62 72 40Q66 25 51 31Z" fill="#d95650" stroke="#8c493d" stroke-width="4"/>
      <path d="M49 30Q45 19 53 12" fill="none" stroke="#71523a" stroke-width="4" stroke-linecap="round"/>
      <path d="M51 22Q61 10 73 15Q67 28 52 29" fill="#78a456" stroke="#526f43" stroke-width="3"/>
      <path d="M31 43Q35 35 41 35" fill="none" stroke="#f28a72" stroke-width="4" stroke-linecap="round"/>"""),
    "orange": ("#e78d3f", """
      <circle cx="49" cy="53" r="29" fill="#ee963e" stroke="#8f5c37" stroke-width="4"/>
      <path d="M48 24Q47 17 54 13" fill="none" stroke="#79583c" stroke-width="4" stroke-linecap="round"/>
      <path d="M51 20Q62 9 73 15Q66 27 52 28" fill="#77a457" stroke="#526f43" stroke-width="3"/>
      <circle cx="49" cy="53" r="3" fill="#ffd77a"/><path d="M32 44Q36 35 44 32" fill="none" stroke="#ffc477" stroke-width="4" stroke-linecap="round"/>"""),
    "lemon": ("#e7ca4d", """
      <path d="M18 54Q28 48 32 34Q47 20 62 31Q70 37 81 34Q78 47 83 57Q72 73 56 72Q40 84 27 72Q20 65 18 54Z" fill="#f1d65a" stroke="#8b7640" stroke-width="4" stroke-linejoin="round"/>
      <path d="M44 28Q46 18 54 12" fill="none" stroke="#79583c" stroke-width="4" stroke-linecap="round"/>
      <path d="M52 20Q64 9 74 16Q66 28 53 28" fill="#77a457" stroke="#526f43" stroke-width="3"/>
      <path d="M32 52Q43 39 56 39" fill="none" stroke="#ffe993" stroke-width="4" stroke-linecap="round"/>"""),
    "peach": ("#e9a080", """
      <path d="M49 33Q37 22 28 34Q17 47 28 67Q37 84 49 76Q63 85 72 68Q82 47 69 34Q59 23 49 33Z" fill="#efa98a" stroke="#925f4e" stroke-width="4"/>
      <path d="M49 32Q45 20 52 12" fill="none" stroke="#76573d" stroke-width="4" stroke-linecap="round"/>
      <path d="M51 22Q63 10 74 16Q66 29 52 29" fill="#78a457" stroke="#526f43" stroke-width="3"/>
      <path d="M51 39Q45 52 51 70" fill="none" stroke="#d17b68" stroke-width="3"/><path d="M30 46Q34 38 41 37" fill="none" stroke="#ffd1ae" stroke-width="4" stroke-linecap="round"/>"""),
    "cabbage": ("#76a95f", """
      <path d="M47 27Q33 14 26 28Q10 30 17 48Q9 61 27 68Q31 84 48 76Q65 84 71 68Q88 60 78 46Q83 29 67 29Q58 16 47 27Z" fill="#8fbd70" stroke="#587849" stroke-width="4"/>
      <path d="M47 70Q25 62 25 43Q37 39 47 57Q49 38 66 35Q72 50 56 68Q68 58 73 58" fill="none" stroke="#5f8b50" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M47 57Q37 48 31 47M51 58Q57 47 65 43" fill="none" stroke="#c4dc92" stroke-width="3" stroke-linecap="round"/>"""),
    "lettuce": ("#87b867", """
      <path d="M48 77Q18 80 17 58Q7 43 27 35Q25 18 42 25Q51 10 61 24Q80 18 74 39Q91 49 77 62Q75 79 48 77Z" fill="#9bc875" stroke="#587849" stroke-width="4"/>
      <path d="M47 72Q29 60 30 42Q42 39 48 59Q50 37 64 34Q72 48 56 67Q68 56 73 52" fill="none" stroke="#5f8b50" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M44 53Q39 45 34 44M53 55Q57 44 63 42" fill="none" stroke="#d4e7a6" stroke-width="3" stroke-linecap="round"/>"""),
    "eggplant": ("#65447e", """
      <path d="M31 27Q50 15 67 31Q79 44 69 64Q59 82 42 79Q29 77 26 63Q22 49 31 27Z" transform="rotate(-27 48 50)" fill="#76518f" stroke="#513e67" stroke-width="4"/>
      <path d="M38 31Q52 25 63 36" fill="none" stroke="#a27eb2" stroke-width="4" stroke-linecap="round"/>
      <path d="M39 31Q31 21 22 23L32 34Q21 35 20 43Q32 40 39 34Q45 42 50 41L46 33Q58 34 62 28Q52 24 42 30Z" fill="#79a457" stroke="#526f43" stroke-width="3"/>
      <path d="M25 42Q21 56 31 65" fill="none" stroke="#8a6aa0" stroke-width="3" stroke-linecap="round"/>"""),
    "cucumber": ("#64a75e", """
      <path d="M33 18Q55 14 63 31L70 65Q70 80 55 82Q41 84 36 68L27 36Q25 23 33 18Z" fill="#70b568" stroke="#527444" stroke-width="4"/>
      <path d="M34 27Q43 31 47 43M40 20Q49 29 53 43M51 22Q57 31 60 41" fill="none" stroke="#499150" stroke-width="3" stroke-linecap="round"/>
      <g fill="#c1d97c"><circle cx="31" cy="39" r="2.5"/><circle cx="58" cy="52" r="2.5"/><circle cx="39" cy="58" r="2.5"/><circle cx="61" cy="67" r="2.5"/><circle cx="45" cy="73" r="2.5"/></g>"""),
    "corn": ("#e4c453", """
      <path d="M28 74Q19 45 31 24Q45 8 61 23Q77 45 69 74Q56 64 49 42Q43 65 28 74Z" fill="#70a35a" stroke="#526f43" stroke-width="4" stroke-linejoin="round"/>
      <path d="M37 26Q45 18 55 25Q65 40 59 66Q51 75 39 65Q31 45 37 26Z" fill="#f0ce5a" stroke="#8a7040" stroke-width="4"/>
      <g fill="#ffdf74" stroke="#c19a44" stroke-width="1.5"><circle cx="42" cy="33" r="3"/><circle cx="51" cy="33" r="3"/><circle cx="58" cy="39" r="3"/><circle cx="40" cy="44" r="3"/><circle cx="49" cy="44" r="3"/><circle cx="57" cy="50" r="3"/><circle cx="43" cy="55" r="3"/><circle cx="52" cy="59" r="3"/></g>"""),
    "pumpkin": ("#dc843e", """
      <path d="M48 29Q24 18 20 44Q12 68 32 77Q41 82 48 75Q58 83 69 75Q88 65 77 41Q69 19 48 29Z" fill="#ec9644" stroke="#8d5939" stroke-width="4"/>
      <path d="M48 30Q33 43 36 70M48 29Q56 43 56 74M48 29Q69 40 66 70" fill="none" stroke="#c97839" stroke-width="4" stroke-linecap="round"/>
      <path d="M47 31Q43 20 50 14Q59 13 58 23L54 33" fill="#668d4d" stroke="#526f43" stroke-width="3"/>"""),
    "onion": ("#c7ad91", """
      <path d="M48 25Q62 38 69 53Q71 71 50 78Q27 76 28 55Q33 40 48 25Z" fill="#d8bea0" stroke="#80694e" stroke-width="4"/>
      <path d="M48 26Q38 17 36 8M49 26Q49 13 56 6M49 26Q62 17 67 11" fill="none" stroke="#729554" stroke-width="5" stroke-linecap="round"/>
      <path d="M39 45Q34 57 39 68M50 37Q47 55 50 73M60 45Q66 57 60 68" fill="none" stroke="#b3997f" stroke-width="3" stroke-linecap="round"/>
      <path d="M45 77l-3 7m8-7 1 8m5-9 4 6" fill="none" stroke="#80694e" stroke-width="2.5" stroke-linecap="round"/>"""),
    "garlic": ("#e2d8c2", """
      <path d="M47 29Q37 20 33 30Q18 34 22 54Q25 73 44 77Q50 80 56 76Q75 70 75 51Q74 34 60 29Q55 20 47 29Z" fill="#f0e7d5" stroke="#82735b" stroke-width="4"/>
      <path d="M47 30Q43 20 45 11M51 30Q58 18 68 17" fill="none" stroke="#729554" stroke-width="5" stroke-linecap="round"/>
      <path d="M48 33Q36 45 40 68M50 34Q61 45 58 68M47 37Q48 56 49 75" fill="none" stroke="#d4c8ad" stroke-width="3" stroke-linecap="round"/>
      <path d="M45 77l-3 6m8-6 1 7m5-8 4 6" fill="none" stroke="#82735b" stroke-width="2.5" stroke-linecap="round"/>"""),
    "bellpepper": ("#60a052", """
      <path d="M46 31Q33 20 24 31Q15 43 22 65Q28 81 40 75Q50 83 58 76Q72 82 77 64Q82 42 70 31Q60 22 51 32Z" fill="#70b55e" stroke="#4f7545" stroke-width="4"/>
      <path d="M49 32Q47 19 55 12Q63 16 59 28" fill="#67904d" stroke="#4f7545" stroke-width="3"/>
      <path d="M32 41Q28 52 34 64M60 40Q68 50 62 66" fill="none" stroke="#94ca72" stroke-width="4" stroke-linecap="round"/>"""),
    "broccoli": ("#57935a", """
      <path d="M40 53Q34 42 42 34Q39 20 52 18Q64 17 66 31Q79 32 78 45Q78 56 65 59L64 76L37 76Z" fill="#68a763" stroke="#4c7048" stroke-width="4" stroke-linejoin="round"/>
      <path d="M42 56Q37 44 25 47Q15 42 21 32Q26 22 38 28Q44 15 56 22Q67 16 74 27Q85 31 80 43Q79 54 64 57" fill="#5c995b" stroke="#4c7048" stroke-width="4" stroke-linejoin="round"/>
      <circle cx="37" cy="34" r="5" fill="#82ba6d"/><circle cx="55" cy="28" r="5" fill="#82ba6d"/><circle cx="70" cy="36" r="5" fill="#82ba6d"/>
      <path d="M45 63v9m10-10v10" stroke="#9ccc79" stroke-width="3" stroke-linecap="round"/>"""),
    "cauliflower": ("#e1dfcf", """
      <path d="M37 56Q24 55 24 44Q21 33 34 29Q38 17 49 22Q59 14 67 26Q79 27 77 40Q82 52 66 57L64 75L39 75Z" fill="#f0eee0" stroke="#8b8873" stroke-width="4" stroke-linejoin="round"/>
      <g fill="#fffdf0" stroke="#aaa58e" stroke-width="2.5"><circle cx="35" cy="36" r="8"/><circle cx="49" cy="30" r="9"/><circle cx="64" cy="35" r="8"/><circle cx="42" cy="46" r="9"/><circle cx="58" cy="46" r="10"/></g>
      <path d="M42 61Q35 70 34 75M59 61Q67 68 68 75" fill="none" stroke="#77a05b" stroke-width="4" stroke-linecap="round"/>"""),
    "radish": ("#d55668", """
      <path d="M47 28Q31 23 27 36Q21 49 35 59Q43 66 48 80Q55 65 66 56Q78 44 67 32Q58 23 47 28Z" fill="#e45d72" stroke="#92505a" stroke-width="4"/>
      <path d="M48 30Q38 17 32 11M48 29Q49 12 57 7M50 30Q65 14 73 17" fill="none" stroke="#76a458" stroke-width="5" stroke-linecap="round"/>
      <path d="M44 65Q48 72 48 80" fill="none" stroke="#fff1d8" stroke-width="7" stroke-linecap="round"/>"""),
}


def write_assets() -> int:
    written = 0
    for crop_id, crop in DATA.items():
        if crop_id not in ART:
            continue
        color, shape = ART[crop_id]
        folder = "fruits" if crop["category"] == "fruit" else "vegetables"
        crop_path = ROOT / "assets/crops" / folder / f"{crop_id}.svg"
        crop_path.parent.mkdir(parents=True, exist_ok=True)
        if not crop_path.exists():
            crop_path.write_text(
                '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">\n'
                '<ellipse cx="48" cy="86" rx="25" ry="4" fill="#5d6845" opacity=".2"/>\n'
                f'{shape}\n</svg>\n', encoding="utf-8")
            written += 1

        seed_id = crop["seed_item"]
        seed_path = ROOT / "assets/crops/seeds" / f"{seed_id}.svg"
        if not seed_path.exists():
            seed_path.write_text(
                '<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80" viewBox="0 0 80 80">\n'
                '<rect x="16" y="10" width="48" height="60" rx="7" fill="#f3e2be" stroke="#705239" stroke-width="3.5"/>\n'
                f'<path d="M19 15Q19 12 24 12H56Q61 12 61 15V25H19Z" fill="{color}" stroke="#705239" stroke-width="2.5"/>\n'
                '<path d="M25 30H55V62H25Z" rx="4" fill="#fbf4e2"/>\n'
                '<defs><clipPath id="packet"><rect x="25" y="29" width="30" height="34" rx="4"/></clipPath></defs>\n'
                f'<g clip-path="url(#packet)" transform="translate(18 27) scale(.46)">{shape}</g>\n'
                '<circle cx="24" cy="18" r="2" fill="#fff7e2"/><circle cx="56" cy="18" r="2" fill="#fff7e2"/>\n'
                '</svg>\n', encoding="utf-8")
            written += 1
    return written


if __name__ == "__main__":
    print(f"Generated {write_assets()} missing crop and seed SVGs.")
