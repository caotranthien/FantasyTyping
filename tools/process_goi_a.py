import os
import sys
import glob
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from process_assets import remove_magenta, find_row_bounds, pack_strip

SRC_DIR = r"C:\Users\NeihtNart\Downloads\Goi_A"
PROJ_DIR = r"d:\SourceCode\FantasyTyping\fantasy-typing"
HERO_DIR = os.path.join(PROJ_DIR, "assets", "sprites", "heroes")


def min_seam_x(alpha: np.ndarray, x_lo: int, x_hi: int) -> np.ndarray:
    """Find a top-to-bottom path inside [x_lo, x_hi) crossing the fewest foreground pixels."""
    h, _ = alpha.shape
    sub = alpha[:, x_lo:x_hi].astype(np.int32) * 100
    sw = x_hi - x_lo
    dp = np.zeros((h, sw), dtype=np.int32)
    parent = np.zeros((h, sw), dtype=np.int16)
    dp[0] = sub[0]
    for y in range(1, h):
        prev = dp[y - 1]
        for x in range(sw):
            best_c = prev[x]
            best_p = x
            if x > 0 and prev[x - 1] + 1 < best_c:
                best_c = prev[x - 1] + 1
                best_p = x - 1
            if x < sw - 1 and prev[x + 1] + 1 < best_c:
                best_c = prev[x + 1] + 1
                best_p = x + 1
            dp[y, x] = sub[y, x] + best_c
            parent[y, x] = best_p
    cur = int(np.argmin(dp[h - 1]))
    path = np.zeros(h, dtype=np.int32)
    for y in range(h - 1, -1, -1):
        path[y] = x_lo + cur
        cur = int(parent[y, cur])
    return path


def slice_row_seams(rgba: Image.Image, y0: int, y1: int, count: int, search_pad: int = 24):
    """Slice a horizontal row into `count` frames using curved min-cost seams through transparent space."""
    sub_im = rgba.crop((0, y0, rgba.width, y1))
    arr = np.array(sub_im)
    alpha = arr[:, :, 3] > 0
    h, w = alpha.shape

    seams = [np.zeros(h, dtype=np.int32)]
    for k in range(1, count):
        est = int(round(w * k / count))
        lo = max(4, est - search_pad)
        hi = min(w - 4, est + search_pad)
        seams.append(min_seam_x(alpha, lo, hi))
    seams.append(np.full(h, w, dtype=np.int32))

    yy, xx = np.mgrid[0:h, 0:w]
    frames = []
    for i in range(count):
        left = seams[i][:, None]
        right = seams[i + 1][:, None]
        mask = (xx >= left) & (xx < right)
        part = arr.copy()
        part[~mask, 3] = 0
        im_part = Image.fromarray(part, "RGBA")
        bb = im_part.getbbox()
        if bb:
            frames.append(im_part.crop(bb))
    return frames


def split_tall_rows(rgba: Image.Image, rows):
    """If two vertical rows touched slightly (height > 175px), split at the horizontal valley."""
    alpha = np.array(rgba)[:, :, 3] > 0
    row_proj = alpha.sum(axis=1)
    out = []
    for (y0, y1) in rows:
        if (y1 - y0) > 175:
            mid = (y0 + y1) // 2
            lo = max(y0 + 30, mid - 35)
            hi = min(y1 - 30, mid + 35)
            cut_y = lo + int(np.argmin(row_proj[lo:hi]))
            out.append((y0, cut_y))
            out.append((cut_y, y1))
        else:
            out.append((y0, y1))
    return out


def main():
    os.makedirs(HERO_DIR, exist_ok=True)
    files = sorted(glob.glob(os.path.join(SRC_DIR, "hero_*_t*.webp")))
    total = 0
    for p in files:
        base = os.path.splitext(os.path.basename(p))[0]
        short = base.replace("hero_", "", 1)
        rgba = remove_magenta(Image.open(p))
        rows = find_row_bounds(rgba, min_gap=8, min_len=24, min_px=6)
        rows = split_tall_rows(rgba, rows)
        if not rows:
            print(f"[WARN] No rows in {base}")
            continue

        idle_frames = slice_row_seams(rgba, rows[0][0], rows[0][1], 4, search_pad=22)

        if len(rows) == 1:
            atk_frames = idle_frames
        elif len(rows) == 2:
            atk_frames = slice_row_seams(rgba, rows[1][0], rows[1][1], 6, search_pad=14)
        else:
            r_a = rows[-2]
            r_b = rows[-1]
            atk_frames = (
                slice_row_seams(rgba, r_a[0], r_a[1], 3, search_pad=26)
                + slice_row_seams(rgba, r_b[0], r_b[1], 3, search_pad=26)
            )

        ni = pack_strip(idle_frames, os.path.join(HERO_DIR, f"{short}_idle.png"), 72, 72, align="bottom", pad=4)
        na = pack_strip(atk_frames, os.path.join(HERO_DIR, f"{short}_attack.png"), 72, 72, align="bottom", pad=4)
        if ni != 4 or na != 6:
            print(f"  [CHECK] {short}: idle={ni}, atk={na}, rows={len(rows)}")
        total += 2

    print(f"\nDONE! Re-sliced {total} hero animation strips with min-cost seams.")


if __name__ == "__main__":
    main()
