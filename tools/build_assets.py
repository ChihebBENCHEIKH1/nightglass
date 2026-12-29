"""Generate Nightglass' original lantern model, pixel art and pulse textures."""

from math import exp
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
PALETTES = {
    "amber": ((96, 35, 17), (255, 164, 56), (255, 243, 188)),
    "teal": ((10, 63, 68), (52, 228, 204), (211, 255, 238)),
    "violet": ((53, 31, 77), (202, 117, 252), (251, 218, 255)),
}
MATERIALS = {"brass": (0, 0), "glass": (32, 0), "iron": (0, 32), "trim": (32, 32)}


def mix(a, b, amount):
    return tuple(round(low + (high - low) * amount) for low, high in zip(a, b))


def texture_atlas(shadow, middle, light):
    atlas = Image.new("RGB", (64, 64))
    for y in range(32):
        for x in range(32):
            grain = ((x * 73 + y * 151 + x * y * 13) % 19) / 100
            edge = min(x, y, 31 - x, 31 - y)
            brass = mix((58, 36, 32), (174, 118, 72), y / 48 + grain)
            iron = mix((23, 22, 32), (68, 62, 73), y / 65 + grain)
            trim = mix((78, 49, 40), (230, 165, 92), (x + y) / 90 + grain)
            if edge == 0:
                brass, trim = (58, 37, 32), (83, 49, 34)
            elif edge == 1:
                brass, trim = (176, 113, 64), (208, 153, 84)

            dx, dy = abs(x - 15.5), abs(y - 15.5)
            glow = exp(-((dx / 12) ** 2 + (dy / 11) ** 2))
            glass = mix(shadow, middle, min(1, 0.08 + glow + grain))
            if dx + dy * 0.65 < 9:
                glass = mix(glass, light, min(0.95, glow * 0.66 + grain))
            if edge <= 2 or abs(dx + dy * 0.72 - 11) < 0.65:
                glass = mix(glass, shadow, 0.63)
            if dx < 1 or dy < 1 and dx < 5:
                glass = mix(glass, light, max(0, (12 - dy) / 14))

            for material, pixel in zip(MATERIALS, (brass, glass, iron, trim)):
                left, top = MATERIALS[material]
                atlas.putpixel((left + x, top + y), pixel)
    return atlas


def icon(shadow, middle, light):
    canvas = Image.new("RGBA", (32, 32))
    draw = ImageDraw.Draw(canvas)
    draw.rectangle((12, 2, 19, 7), outline=(200, 139, 79), width=2)
    draw.polygon([(7, 11), (10, 7), (21, 7), (25, 11)], fill=(83, 52, 43))
    draw.line((8, 10, 23, 10), fill=(205, 145, 86), width=2)
    draw.rectangle((8, 12, 23, 26), fill=(49, 33, 36))
    draw.rectangle((10, 13, 21, 24), fill=shadow)
    draw.rectangle((12, 14, 19, 23), fill=middle)
    draw.polygon([(15, 14), (19, 19), (15, 23), (12, 19)], fill=light)
    draw.line((8, 12, 8, 26), fill=(156, 100, 60), width=2)
    draw.line((22, 12, 22, 26), fill=(114, 74, 53), width=2)
    draw.rectangle((6, 26, 25, 28), fill=(149, 91, 54))
    draw.rectangle((7, 29, 24, 30), fill=(67, 46, 46))
    return canvas


def light_sprite(middle, light, halo):
    size = 32 if halo else 12
    canvas = Image.new("RGBA", (size, size))
    for y in range(size):
        for x in range(size):
            dx = abs((x + 0.5) / size * 2 - 1)
            dy = abs((y + 0.5) / size * 2 - 1)
            radius = (dx * dx + dy * dy) ** 0.5
            falloff = max(0, 1 - radius)
            cross = max(0, 1 - min(dx, dy) * 12 - max(dx, dy) * 1.1)
            alpha = min(1, (falloff ** 2) * (0.55 if halo else 1.35) + cross * 0.52)
            color = mix(middle, light, min(1, falloff + cross / 3))
            canvas.putpixel((x, y), (*color, round(255 * alpha)))
    return canvas


def lantern_mesh():
    lines = ["# Nightglass signal lantern", "o nightglass_lantern"]
    for left, top in MATERIALS.values():
        for u, v in ((0.5, 31.5), (31.5, 31.5), (31.5, 0.5), (0.5, 0.5)):
            lines.append(f"vt {(left + u) / 64:.6f} {1 - (top + v) / 64:.6f}")
    count = 0

    def box(material, x, y, z, width, height, depth):
        nonlocal count
        x0, x1 = x - width / 2, x + width / 2
        z0, z1 = z - depth / 2, z + depth / 2
        y1 = y + height
        vertices = (
            (x0, y, z0), (x1, y, z0), (x1, y1, z0), (x0, y1, z0),
            (x0, y, z1), (x1, y, z1), (x1, y1, z1), (x0, y1, z1),
        )
        lines.extend(f"v {vx:.5f} {vy:.5f} {vz:.5f}" for vx, vy, vz in vertices)
        uv = list(MATERIALS).index(material) * 4
        for face in ((2, 1, 4, 3), (5, 6, 7, 8), (1, 5, 8, 4), (6, 2, 3, 7), (1, 2, 6, 5), (8, 7, 3, 4)):
            lines.append("f " + " ".join(f"{count + vertex}/{uv + i}" for i, vertex in enumerate(face, 1)))
        count += 8

    box("iron", 0, -0.50, 0, 0.58, 0.08, 0.58)
    box("trim", 0, -0.42, 0, 0.53, 0.047, 0.53)
    box("brass", 0, -0.373, 0, 0.46, 0.057, 0.46)
    box("glass", 0, -0.316, 0, 0.398, 0.50, 0.398)
    for x in (-0.209, 0.209):
        for z in (-0.209, 0.209):
            box("brass", x, -0.316, z, 0.061, 0.50, 0.061)
            box("trim", x, -0.263, z, 0.073, 0.033, 0.073)
            box("trim", x, 0.124, z, 0.073, 0.033, 0.073)
    box("iron", 0, 0.184, 0, 0.51, 0.059, 0.51)
    box("trim", 0, 0.243, 0, 0.56, 0.043, 0.56)
    box("brass", 0, 0.286, 0, 0.435, 0.045, 0.435)
    box("iron", 0, 0.331, 0, 0.24, 0.024, 0.24)
    for x in (-0.071, 0.071):
        box("brass", x, 0.355, 0, 0.037, 0.07, 0.048)
    box("trim", 0, 0.425, 0, 0.179, 0.037, 0.048)
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    (ROOT / "models/nightglass_lantern.obj").write_text(lantern_mesh(), encoding="utf-8")
    for key, (shadow, middle, light) in PALETTES.items():
        texture_atlas(shadow, middle, light).save(ROOT / f"textures/nightglass_lantern_{key}.png")
        icon(shadow, middle, light).save(ROOT / f"textures/nightglass_icon_{key}.png")
        light_sprite(middle, light, True).save(ROOT / f"textures/nightglass_halo_{key}.png")
        light_sprite(middle, light, False).save(ROOT / f"textures/nightglass_spark_{key}.png")
