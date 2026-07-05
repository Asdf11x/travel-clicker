"""Fast parallax compose + reference comparison (mirrors parallax_forest.gd city/ocean defs)."""
from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
W, H = 928, 422
BG = (19, 26, 23, 255)
CITY_M = 3600.0
OCEAN_M = 1200.0


def crop_resize(path: Path, reg: tuple[int, int, int, int], dh: int) -> Image.Image:
    x, y, rw, rh = reg
    im = Image.open(path).convert("RGBA").crop((x, y, x + rw, y + rh))
    dw = max(W, int(rw * dh / rh))
    return im.resize((dw, dh), Image.Resampling.NEAREST)


def y_pos(reg_y: int, master: float, dh: int, *, bottom: bool = False, y_ratio: float | None = None, y_off: float = 0.0) -> int:
    if bottom:
        return H - dh
    if y_ratio is not None:
        return int(H * y_ratio + y_off)
    return int(H * reg_y / master + y_off)


def tile_paste(canvas: Image.Image, layer: Image.Image, y: int, scroll: float, speed: float) -> None:
    dw = layer.size[0]
    period = max(1.0, dw - 2.0)
    x0 = int(-(scroll * speed) % period)
    for i in range(3):
        canvas.paste(layer, (x0 + int(i * period), y), layer)


def compose_city(scroll: float) -> Image.Image:
    base = ROOT / "assets/background/city"
    c = Image.new("RGBA", (W, H), BG)
    defs = [
		("skycolor.png", (0, 0, 5700, 1200), 0.5, {"hr": 0.55}),
        ("moon.png", (4776, 108, 688, 476), 0.35, {"single": "right"}),
        ("skycloud.png", (0, 648, 5700, 547), 0.7, {}),
        ("skycloud.png", (0, 1200, 5700, 389), 0.95, {}),
        ("backhill.png", (0, 1767, 5700, 449), 2.2, {}),
        ("backbuilding1.png", (0, 1662, 5700, 531), 1.8, {}),
        ("backbuilding3.png", (0, 1830, 5700, 387), 2.0, {}),
        ("backbuilding2.png", (0, 1917, 5700, 300), 2.8, {}),
        ("riversidebuilding.png", (0, 1887, 5700, 432), 4.0, {}),
        ("riverbankwithpeople.png", (0, 2082, 5700, 270), 6.0, {}),
        ("watercolor.png", (0, 2352, 5700, 1248), 7.0, {"bottom": True}),
        ("reflectcloud.png", (0, 2793, 5700, 189), 7.5, {"y_off": -58}),
        ("reflectbuilding.png", (0, 2085, 5700, 435), 8.0, {"y_off": 32}),
        ("reflectriverbank.png", (0, 2148, 5700, 276), 8.2, {"y_off": 25}),
        ("barge river.png", (0, 2478, 5700, 237), 8.5, {}),
        ("frontforest.png", (0, 2800, 5700, 800), 13.0, {"bottom": True}),
    ]
    for fname, reg, speed, opts in defs:
        hr = opts.get("hr", reg[3] / CITY_M)
        dh = max(1, int(H * hr))
        layer = crop_resize(base / fname, reg, dh)
        y = y_pos(reg[1], CITY_M, dh, bottom=opts.get("bottom", False), y_off=opts.get("y_off", 0.0))
        if opts.get("single") == "right":
            c.paste(layer, (W - layer.size[0] - int(scroll * speed), y), layer)
        else:
            tile_paste(c, layer, y, scroll, speed)
    return c


def compose_ocean(scroll: float) -> Image.Image:
    base = ROOT / "assets/background/ocean"
    c = Image.new("RGBA", (W, H), BG)
    defs = [
        ("0 ocean sky and sun.png", (0, 0, 3800, 774), 0.6, {}),
        ("3 ocean clouds.png", (0, 7, 3800, 740), 1.0, {}),
        ("4 ocean back mountain.png", (0, 617, 3800, 184), 3.5, {}),
        ("1 ocean sea.png", (0, 763, 3800, 302), 2.0, {}),
        ("2 ocean sun light.png", (536, 759, 1464, 290), 0.4, {"single": "center"}),
        ("6 ocean wave.png", (0, 974, 3800, 71), 16.0, {"y_off": -95}),
        ("5 ocean sand.png", (0, 1034, 3800, 166), 8.0, {"bottom": True, "hr": 0.18}),
    ]
    for fname, reg, speed, opts in defs:
        hr = opts.get("hr", reg[3] / OCEAN_M)
        dh = max(1, int(H * hr))
        layer = crop_resize(base / fname, reg, dh)
        y = y_pos(reg[1], OCEAN_M, dh, bottom=opts.get("bottom", False))
        if opts.get("single") == "center":
            c.paste(layer, ((W - layer.size[0]) // 2 - int(scroll * speed), y), layer)
        else:
            tile_paste(c, layer, y, scroll, speed)
    return c


def score(ref: Image.Image, got: Image.Image) -> float:
    ref = ref.resize((W, H), Image.Resampling.NEAREST).convert("RGB")
    got = got.convert("RGB")
    s = 0
    for y in range(0, H, 3):
        for x in range(0, W, 6):
            a, b = ref.getpixel((x, y)), got.getpixel((x, y))
            s += sum(abs(a[i] - b[i]) for i in range(3))
    return s


def gaps(img: Image.Image) -> int:
    bg = {(19, 26, 23), (31, 25, 23)}
    rgb = img.convert("RGB")
    return sum(1 for y in range(175, 220) if rgb.getpixel((W // 2, y)) in bg)


def side_by_side(ref: Image.Image, got: Image.Image, out: Path) -> None:
    ref = ref.resize((W, H), Image.Resampling.NEAREST).convert("RGB")
    got = got.convert("RGB").resize((W, H), Image.Resampling.NEAREST)
    combo = Image.new("RGB", (W * 2, H))
    combo.paste(ref, (0, 0))
    combo.paste(got, (W, 0))
    combo.save(out)


if __name__ == "__main__":
    out = ROOT / "screenshots"
    city_ref = Image.open(ROOT / "assets/background/city_reference.PNG")
    ocean_ref = Image.open(ROOT / "assets/background/ocean_reference.PNG")

    best = (1e18, 0)
    for scroll in range(0, 401, 10):
        img = compose_city(scroll)
        if gaps(img) > 0:
            continue
        sc = score(city_ref, img)
        if sc < best[0]:
            best = (sc, scroll)

    print("city", best, "gaps@0", gaps(compose_city(0)))
    city = compose_city(best[1])
    city.save(out / "parallax_city_tuned.png")
    side_by_side(city_ref, city, out / "compare_city.png")

    best_o = (1e18, 0)
    for scroll in [0, 30, 60, 90]:
        sc = score(ocean_ref, compose_ocean(scroll))
        if sc < best_o[0]:
            best_o = (sc, scroll)

    print("ocean", best_o)
    ocean = compose_ocean(best_o[1])
    ocean.save(out / "parallax_ocean_tuned.png")
    side_by_side(ocean_ref, ocean, out / "compare_ocean.png")
