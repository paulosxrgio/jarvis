#!/usr/bin/env python3
"""Draws Jarvis's app icon and menu bar icon (original artwork, no Coucou asset).

The icon: a graphite squircle on the macOS icon grid, a black "island" capsule across it with a
hairline edge, and one small green activity light, the way the island looks on screen.
The menu bar icon: the same capsule as a template image (macOS tints it).

Usage: python3 fork/branding/make-icons.py <out Assets.xcassets>   (needs Pillow)
"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFilter

SS = 4  # supersampling

def squircle_mask(size, rect, radius):
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle(rect, radius=radius, fill=255)
    return m

def vertical_gradient(size, top, bottom):
    g = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / (size - 1)
        g.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return g.resize((size, size))

def app_icon(px):
    S = 1024 * SS
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    inset, side = 100 * SS, 824 * SS
    rect = (inset, inset, inset + side, inset + side)
    radius = int(185 * SS)
    # soft drop shadow, as on the macOS icon grid
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((rect[0], rect[1] + 12 * SS, rect[2], rect[3] + 12 * SS), radius=radius, fill=(0, 0, 0, 110))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18 * SS)))
    # graphite body, very light vertical gradient
    body = vertical_gradient(S, (52, 54, 60), (22, 23, 26)).convert("RGBA")
    img.paste(body, (0, 0), squircle_mask(S, rect, radius))
    d = ImageDraw.Draw(img)
    # hairline highlight on the top edge
    d.rounded_rectangle(rect, radius=radius, outline=(255, 255, 255, 34), width=3 * SS)
    # the island
    w, h = 560 * SS, 168 * SS
    cx, cy = S // 2, S // 2 - 20 * SS
    island = (cx - w // 2, cy - h // 2, cx + w // 2, cy + h // 2)
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).rounded_rectangle(island, radius=h // 2, fill=(0, 0, 0, 150))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(26 * SS)))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(island, radius=h // 2, fill=(0, 0, 0, 255), outline=(255, 255, 255, 26), width=2 * SS)
    # activity light (system green) and its halo
    r = 30 * SS
    lx, ly = island[2] - h // 2, cy
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(halo).ellipse((lx - r * 2, ly - r * 2, lx + r * 2, ly + r * 2), fill=(48, 209, 88, 90))
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(20 * SS)))
    d = ImageDraw.Draw(img)
    d.ellipse((lx - r, ly - r, lx + r, ly + r), fill=(48, 209, 88, 255))
    # a short bar on the left: the "content" of the island
    bx = island[0] + h // 2 - 10 * SS
    d.rounded_rectangle((bx, cy - 9 * SS, bx + 170 * SS, cy + 9 * SS), radius=9 * SS, fill=(255, 255, 255, 210))
    return img.resize((px, px), Image.LANCZOS)

def menubar(scale):
    w, h = 24 * scale, 18 * scale
    S = SS
    img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cw, ch = 20 * scale * S, 7 * scale * S
    x0, y0 = (w * S - cw) // 2, (h * S - ch) // 2
    d.rounded_rectangle((x0, y0, x0 + cw, y0 + ch), radius=ch // 2, fill=(0, 0, 0, 255))
    r = int(1.4 * scale * S)
    lx, ly = x0 + cw - ch // 2, y0 + ch // 2
    d.ellipse((lx - r, ly - r, lx + r, ly + r), fill=(0, 0, 0, 0))  # punched light
    return img.resize((w, h), Image.LANCZOS)

def main(out):
    appicon = os.path.join(out, "AppIcon.appiconset"); os.makedirs(appicon, exist_ok=True)
    images = []
    master = app_icon(1024)
    for size in (16, 32, 128, 256, 512):
        for scale in (1, 2):
            name = f"icon_{size}x{size}{'@2x' if scale == 2 else ''}.png"
            master.resize((size * scale, size * scale), Image.LANCZOS).save(os.path.join(appicon, name))
            images.append({"idiom": "mac", "size": f"{size}x{size}", "scale": f"{scale}x", "filename": name})
    json.dump({"images": images, "info": {"author": "jarvis", "version": 1}}, open(os.path.join(appicon, "Contents.json"), "w"), indent=2)
    mb = os.path.join(out, "MenuBarIcon.imageset"); os.makedirs(mb, exist_ok=True)
    imgs = []
    for scale in (1, 2, 3):
        name = f"menubar{'' if scale == 1 else f'@{scale}x'}.png"
        menubar(scale).save(os.path.join(mb, name)); imgs.append({"idiom": "universal", "scale": f"{scale}x", "filename": name})
    json.dump({"images": imgs, "info": {"author": "jarvis", "version": 1}, "properties": {"template-rendering-intent": "template"}},
              open(os.path.join(mb, "Contents.json"), "w"), indent=2)
    json.dump({"info": {"author": "jarvis", "version": 1}}, open(os.path.join(out, "Contents.json"), "w"), indent=2)
    print("icons written to", out)

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "NotchBuddy/JarvisResources/Assets.xcassets")
