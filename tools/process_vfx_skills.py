import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from process_assets import remove_magenta, find_row_bounds, pack_strip
from process_goi_a import slice_row_seams

SRC_DIR = r"C:\Users\NeihtNart\Downloads\skill"
PROJ_DIR = r"d:\SourceCode\FantasyTyping\fantasy-typing"
VFX_DIR = os.path.join(PROJ_DIR, "assets", "sprites", "vfx")


def slice_sheet(fname: str, names: list, frames_per_row: int, fw: int, fh: int, align: str = "center"):
    p = os.path.join(SRC_DIR, fname)
    rgba = remove_magenta(Image.open(p))
    rows = find_row_bounds(rgba, min_gap=6, min_len=14, min_px=5)
    if len(rows) > len(names):
        rows = sorted(sorted(rows, key=lambda r: r[1] - r[0], reverse=True)[:len(names)], key=lambda r: r[0])
    print(f"--- {fname} ({len(rows)} rows) ---")
    count = 0
    for idx, out_name in enumerate(names):
        if idx < len(rows):
            y0, y1 = rows[idx]
            frames = slice_row_seams(rgba, y0, y1, frames_per_row, search_pad=18)
            pack_strip(frames, os.path.join(VFX_DIR, f"{out_name}.png"), fw, fh, align=align, pad=2)
            count += 1
    return count


def main():
    os.makedirs(VFX_DIR, exist_ok=True)
    total = 0
    total += slice_sheet("vfx_class_skills_1.webp", ["vfx_skill_mage", "vfx_skill_assassin", "vfx_skill_knight"], 6, 72, 72, "center")
    total += slice_sheet("vfx_class_skills_2.webp", ["vfx_skill_ranger", "vfx_skill_necromancer"], 6, 72, 72, "center")
    total += slice_sheet("vfx_rune_procs.webp", ["vfx_rune_fire", "vfx_rune_frost", "vfx_rune_lightning", "vfx_rune_poison", "vfx_rune_holy"], 5, 64, 64, "bottom")
    total += slice_sheet("vfx_weapon_enhance_glow.webp", ["vfx_enhance_p4", "vfx_enhance_p7", "vfx_enhance_p10", "vfx_enhance_p13"], 6, 48, 72, "center")
    total += slice_sheet("vfx_weapon_slashes.webp", ["vfx_slash_blade", "vfx_slash_arrow", "vfx_slash_scythe"], 5, 64, 64, "center")
    print(f"\nDONE! Generated {total} VFX animation strips in {VFX_DIR}")


if __name__ == "__main__":
    main()
