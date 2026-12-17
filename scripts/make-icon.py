#!/usr/bin/env python3
"""Generates workbench/Resources/icon_1024.png (run once; output is committed)."""
from PIL import Image, ImageDraw, ImageFilter

S = 1024
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

# macOS-like rounded icon tile with a vertical gradient
margin = 82
tile = Image.new("RGBA", (S, S), (0, 0, 0, 0))
td = ImageDraw.Draw(tile)
td.rounded_rectangle((margin, margin, S - margin, S - margin), radius=180, fill=(14, 22, 36, 255))
# gradient overlay clipped to tile
grad = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(grad)
top = (18, 40, 64)
bottom = (12, 82, 96)
for y in range(S):
    t = y / (S - 1)
    color = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(3)) + (255,)
    gd.line((0, y, S, y), fill=color)
mask = Image.new("L", (S, S), 0)
md = ImageDraw.Draw(mask)
md.rounded_rectangle((margin, margin, S - margin, S - margin), radius=180, fill=255)
img.paste(grad, (0, 0), mask)

# subtle glossy highlight at top
sheen = Image.new("RGBA", (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(sheen)
sd.ellipse((-160, -540, S + 160, 420), fill=(255, 255, 255, 34))
img.alpha_composite(Image.composite(sheen, Image.new("RGBA", (S, S), (0, 0, 0, 0)), Image.new("L", (S, S), 0)))
img = img.filter(ImageFilter.GaussianBlur(0.1))

d = ImageDraw.Draw(img)

# window chrome
inner = (176, 196, S - 176, S - 208)
d.rounded_rectangle(inner, radius=72, fill=(8, 14, 24, 220), outline=(255, 255, 255, 34), width=4)

# header dots
for i, c in enumerate([(255, 107, 97, 235), (255, 199, 76, 235), (80, 207, 138, 235)]):
    cx = inner[0] + 64 + i * 46
    cy = inner[1] + 54
    d.ellipse((cx - 13, cy - 13, cx + 13, cy + 13), fill=c)

# panes: left column, right split into two
pad = 52
gx = inner[0] + pad
gy = inner[1] + 112
gw = inner[2] - inner[0] - pad * 2
gh = inner[3] - gy - pad
gap = 26
left_w = int(gw * 0.44)
d.rounded_rectangle((gx, gy, gx + left_w, gy + gh), radius=34, fill=(47, 217, 183, 235))
# right two panes
rx = gx + left_w + gap
rw = gw - left_w - gap
top_h = int((gh - gap) * 0.56)
d.rounded_rectangle((rx, gy, rx + rw, gy + top_h), radius=34, fill=(238, 244, 252, 235))
d.rounded_rectangle((rx, gy + top_h + gap, rx + rw, gy + gh), radius=34, fill=(120, 168, 255, 225))

# header lines inside panes to hint at apps
def line(x0, y0, w, color, width=14):
    d.rounded_rectangle((x0, y0, x0 + w, y0 + width), radius=width // 2, fill=color)

# left pane: terminal lines
line(gx + 44, gy + 54, int(left_w * 0.5), (8, 44, 54, 150))
line(gx + 44, gy + 102, int(left_w * 0.62), (8, 44, 54, 105))
line(gx + 44, gy + 150, int(left_w * 0.36), (8, 44, 54, 105))
# top right
line(rx + 46, gy + 54, int(rw * 0.38), (20, 34, 56, 120))
line(rx + 46, gy + 104, int(rw * 0.62), (20, 34, 56, 68))
line(rx + 46, gy + 150, int(rw * 0.48), (20, 34, 56, 68))
# bottom right
line(rx + 46, gy + top_h + gap + 54, int(rw * 0.34), (10, 22, 44, 120))
line(rx + 46, gy + top_h + gap + 104, int(rw * 0.56), (10, 22, 44, 72))

# save
img = img.resize((S, S), Image.LANCZOS)
img.save("Resources/icon_1024.png")
print("wrote Resources/icon_1024.png")
