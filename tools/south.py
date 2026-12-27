#!/usr/bin/env python3
"""data/south.bin: Tworków, 9 km south of Racibórz, 1.1 km across (asked: "the White Lady of Tworków"): the ruin of the castle, its park, two ponds and the church, all with the outlines OpenStreetMap has
   (ways 372801373, 186259870, 39750189, 185115271, 239440983; ODbL). The heights, the village street, the cottages and the paths are made up. x = east, z = south, y = metres; 0,0 is the courtyard. The same kind of file as north.bin.
       /opt/anaconda3/bin/python3 -I tools/south.py          (numpy, scipy, pillow; about 5 s; then --import)"""
import io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, CELL, HALF, PX = 367, 3.0, 549.0, 2048
WATER, YARD = 3.0, 8.0
rng = np.random.default_rng(1567); r = random.Random(1876)
PARK = [(242, 47), (238.7, 26.5), (234.2, .2), (221.5, -2.9), (207.8, -8.4), (200, 9.8), (139, -14.2), (73.9, -38.2), (60.3, -34.1), (50.9, -40), (26.1, -56.3), (-19.3, -72.1), (-52.1, -92), (-119.7, -116.9), (-170.3, -143.7), (-238.2, -176.9), (-275.9, -126.1), (-303.7, -79.1),
        (-257.5, -75.4), (-263.5, -3.1), (-264.7, 31.2), (-204.1, 57.3), (-143.6, 70.1), (-141, 39.8), (-99.3, 14.2), (-69.1, -3.3), (-53.2, 10.9), (-52.1, 62.2), (13.1, 58.6), (90.4, 64.3), (117.9, 67.1), (108.2, 26.9), (152.6, 30.7), (207.1, 41.2)]
PONDS = [[(-476.5, -97.1), (-441.9, -84), (-411.8, -71.5), (-370.7, -46.4), (-360, -26.4), (-348.4, -9.6), (-335.2, 2.9), (-338.6, 22.8), (-367.5, 65.9), (-377.3, 67.5), (-444, 14.5), (-476.1, 31.1), (-492.6, 25.9), (-509.3, 5), (-518, -24), (-529.7, -63), (-523.1, -87.6), (-511.2, -96.9)],
         [(-40.2, -84.5), (-34.1, -92.5), (-22.8, -101.1), (-3, -111.7), (16, -120.3), (26.4, -122.8), (37.1, -123.3), (43.3, -118.4), (49, -110.3), (54.8, -99.8), (57.7, -89.7), (62.1, -70), (65.6, -39), (60.3, -38), (50.9, -44), (26.1, -60), (10.7, -66), (-19.3, -76)]]
CHURCH = [(-123.2, 374.6), (-102.4, 370), (-94.5, 367.6), (-87.9, 364.4), (-90.5, 354.7), (-111, 358.5), (-112.5, 353), (-121.8, 354.9), (-120.1, 360.8), (-126.5, 362.3), (-124.9, 368.3)]
ROAD = [(-62, 549), (-64, 440), (-70, 360), (-66, 260), (-48, 170), (-18, 112), (30, 92), (110, 92), (220, 100), (360, 128), (549, 150)]
PATHS = {"court": [(0, 98), (0, 70), (-2, 40), (-3, 12)], "round": [(-2, 52), (34, 44), (44, 22), (44, -12), (28, -34), (-10, -44), (-44, -50), (-58, -24), (-50, 10), (-46, 42), (-24, 50), (-2, 52)], "alley": [(-58, -24), (-110, -44), (-180, -62), (-250, -58), (-318, -30)],
         "park": [(44, 22), (100, 18), (150, 12), (212, 24), (222, 98)], "church": [(-70, 360), (-82, 361)], "pond": [(-10, -44), (-4, -62), (4, -68)]}
STOP = (40.0, 85.6)
## Cottages along the street: x, z, how it's turned (0: its long side runs north), how wide, how long
HOUSES = [(-88, 300, 3, 8.5, 13), (-46, 330, -4, 8, 12), (-90, 246, 6, 8.5, 12), (-44, 270, 5, 9, 14), (-84, 196, 14, 8, 12), (-30, 206, 14, 8.5, 13), (-84, 424, 1, 8.5, 13), (-44, 400, 0, 9, 13), (-46, 470, 0, 8, 12), (86, 112, 90, 8.5, 13), (134, 74, 90, 8, 12), (156, 115, 94, 9, 14), (240, 124, 98, 8.5, 13), (300, 96, 104, 8, 12)]


def curve(pts, closed=False, step=2.0):
    p = np.array(pts, float); n = len(p); out = []
    for i in range(n if closed else n - 1):
        a, b, c, d = (p[(i + k) % n] if closed else p[min(max(i + k, 0), n - 1)] for k in (-1, 0, 1, 2)); m = max(2, int(np.hypot(*(c - b)) / step))
        for t in np.arange(m) / m: out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    if not closed: out.append(p[-1])
    return np.array(out)


def smooth(sig, amp):
    a = ndimage.gaussian_filter(rng.standard_normal((N, N)), sig, mode="reflect"); return a / a.std() * amp


def mask(poly, n, s):                                              # which squares lie inside
    im = Image.new("L", (n, n)); ImageDraw.Draw(im).polygon([((a + HALF) * s, (b + HALF) * s) for a, b in poly], fill=255); return np.asarray(im) > 128


def away(m, step):                                                 # metres to the edge: outside positive, inside negative
    return (ndimage.distance_transform_edt(~m) - ndimage.distance_transform_edt(m)) * step


def main():
    g = np.arange(N) * CELL - HALF; x, z = np.meshgrid(g, g)
    y = 7.4 + smooth(26, 0.8) + smooth(9, 0.25) + 0.0035 * np.clip(x + 200, 0, 700) - 2.6 / (1 + np.exp((x + 235) / 30))          # the valley of the Psina in the west lies lower
    dp = np.minimum.reduce([away(mask(p, N, 1 / CELL), CELL) for p in PONDS])
    w = np.clip((26 - dp) / 18, 0, 1); y = y * (1 - w) + np.minimum(y, 4.5) * w
    w = np.clip((3.0 - dp) / 6, 0, 1); y = y * (1 - w) + (WATER - 1.5) * w
    d = np.hypot(np.maximum(np.abs(x + 4) - 40, 0), np.maximum(np.abs(z - 4) - 38, 0)); w = np.clip(1 - d / 14, 0, 1); w = w * w * (3 - 2 * w); y = y * (1 - w) + YARD * w          # level where the castle stands
    d = np.hypot(np.maximum(np.abs(x + 107) - 24, 0), np.maximum(np.abs(z - 364) - 15, 0)); w = np.clip(1 - d / 12, 0, 1); y = y * (1 - w) + 7.6 * w
    y = ndimage.gaussian_filter(y, 0.6)
    def lay_(line, width, soft, sm):
        im = Image.new("L", (N, N)); ImageDraw.Draw(im).line([((a + HALF) / CELL, (b + HALF) / CELL) for a, b in line], fill=255, width=width)
        w = np.clip(ndimage.gaussian_filter(np.asarray(im) / 255.0, soft) * 1.7, 0, 1); return w * (dp > 4), ndimage.gaussian_filter(y, sm)
    for line in [ROAD] + list(PATHS.values()): w, s = lay_(curve(line), 3, 1.1, 3); y = y * (1 - w) + s * w
    y = y.astype("<f4"); hh = lambda a, b: float(ndimage.map_coordinates(y, [[(b + HALF) / CELL], [(a + HALF) / CELL]], order=1)[0])
    s = PX / (2 * HALF); P = lambda a, b: ((a + HALF) * s, (b + HALF) * s)
    L = {k: Image.new("L", (PX, PX)) for k in ("asphalt", "cobble", "dirt", "pave", "farm", "wood", "house")}; D = {k: ImageDraw.Draw(v) for k, v in L.items()}
    big = np.asarray(Image.fromarray(y).resize((PX, PX), Image.BILINEAR)); n0 = ndimage.gaussian_filter(rng.standard_normal((PX, PX)), 30); n0 /= n0.std()
    pk = mask(PARK, PX, s); dq = np.minimum.reduce([away(mask(p, PX, s), 1 / s) for p in PONDS]); gp = (np.arange(PX) + 0.5) / s - HALF; X, Z = np.meshgrid(gp, gp)
    far = (Z < -190 + 14 * n0) | (X < -390 + 20 * n0) & (Z > 90)                                                                     # a wood on the edge of the map
    L["wood"] = Image.fromarray(np.where((pk & (n0 > -0.9) | far) & (dq > 5) & (np.hypot(X + 4, (Z - 6) * 1.05) > 58), 255, 0).astype(np.uint8)); D["wood"] = ImageDraw.Draw(L["wood"])
    for f in [[(-20, 330), (300, 300), (330, 520), (-20, 530)], [(100, 150), (520, 190), (520, 280), (90, 280)], [(120, -160), (500, -170), (500, 60), (260, 60), (250, -20), (120, -60)], [(-330, 110), (-110, 110), (-120, 330), (-340, 320)], [(-320, 390), (-150, 392), (-150, 530), (-320, 530)]]:
        q = [P(*p) for p in f]; D["wood"].polygon(q, fill=0); D["farm"].polygon(q, fill=255)
    def line(k, pts, wd, col=255):
        q = [P(*p) for p in pts]; D[k].line(q, fill=col, width=max(1, int(wd * s)))
        for a, b in q[::3] + [q[-1]]: D[k].ellipse([a - wd * s / 2, b - wd * s / 2, a + wd * s / 2, b + wd * s / 2], fill=col)
    for pts, wd in [(curve(ROAD), 14)] + [(curve(p), 6) for p in PATHS.values()]: line("wood", pts, wd, 0); line("farm", pts, wd, 0)
    line("asphalt", curve(ROAD), 5.6)
    for k, p in PATHS.items(): line("dirt", curve(p), 2.6 if k == "court" else 2.2)
    D["pave"].rectangle([*P(32, 84), *P(48, 90)], fill=255); D["pave"].polygon([P(*p) for p in [(-7, 88), (7, 88), (5, 74), (-5, 74)]], fill=255); D["cobble"].ellipse([*P(-9, -2), *P(6, 14)], fill=150)
    D["house"].polygon([P(*p) for p in CHURCH], fill=255)
    for a, b, t, wx, wz in HOUSES:
        c, e = math.cos(math.radians(t)), math.sin(math.radians(t)); q = [P(a + u * c + v * e, b - u * e + v * c) for u, v in ((-wx / 2, -wz / 2), (wx / 2, -wz / 2), (wx / 2, wz / 2), (-wx / 2, wz / 2))]; D["house"].polygon(q, fill=255); D["farm"].polygon(q, fill=0)
    bl = lambda k, q: L[k].filter(ImageFilter.GaussianBlur(q)); zero = Image.new("L", (PX, PX))
    pics = [Image.merge("RGB", [bl("asphalt", 1.0), bl("cobble", 2.0), bl("dirt", 1.6)]), Image.merge("RGB", [bl("pave", 1.0), bl("farm", 1.4), bl("wood", 3.0)]), Image.merge("RGB", [zero, zero, zero]), L["house"]]
    A = {k: np.asarray(v) for k, v in L.items()}; ix = lambda a, b: (min(PX - 1, max(0, int((b + HALF) * s))), min(PX - 1, max(0, int((a + HALF) * s)))); at = lambda k, a, b: A[k][ix(a, b)]
    trees, used = [], set()
    def tree(a, b, size, kind, gap):
        k = (int(a // gap), int(b // gap))
        if k in used or max(at(q, a, b) for q in ("asphalt", "dirt", "pave", "farm", "house")) > 40 or dq[ix(a, b)] < 4 or (abs(a + 4) < 47 and -40 < b < 44) or (abs(a) < 13 and 20 < b < 100) or math.hypot(a - STOP[0], b - STOP[1]) < 10: return
        if any(math.hypot(a - h[0], b - h[1]) < 12 for h in HOUSES) or math.hypot(a + 107, (b - 364) * 1.4) < 27: return
        used.add(k); trees.append([round(a, 1), round(b, 1), round(size, 2), kind])
    for name in ("alley", "park"):                                    # old lindens on both sides
        al = curve(PATHS[name], False, 9.0)
        for i in range(1, len(al) - 1):
            t = al[i + 1] - al[i - 1]; t /= np.hypot(*t)
            for e in (-4.2, 4.2): tree(al[i][0] - t[1] * e, al[i][1] + t[0] * e, r.uniform(1.05, 1.35), 0, 3.5)
    for i in range(12000):
        a, b = r.uniform(-542, 542), r.uniform(-542, 542)
        if at("wood", a, b) > 128: tree(a, b, r.uniform(0.8, 1.3), r.choice([0, 0, 0, 1]) if pk[ix(a, b)] else r.choice([0, 0, 1, 2, 2]), 8.6)
    for i in range(240): a, b = r.uniform(-542, 542), r.uniform(-542, 542); tree(a, b, r.uniform(0.55, 0.9), r.choice([0, 1]), 15.0)
    wet = [[int(i), int(j)] for j, i in np.argwhere(np.minimum.reduce([y[:-1, :-1], y[1:, :-1], y[:-1, 1:], y[1:, 1:]]) < WATER + 0.05)]
    blob, toc = io.BytesIO(), {}
    def store(name, data): toc[name] = [blob.tell(), len(data)]; blob.write(data)
    store("ground", y.tobytes())
    for i, im in enumerate(pics): f = io.BytesIO(); im.save(f, "PNG", optimize=True); store("pic%d" % i, f.getvalue())
    rd = lambda c: [[round(float(a), 1), round(float(b), 1)] for a, b in c]
    head = {"half": HALF, "cell": CELL, "n": N, "h0": 180.0, "e0": 0.0, "n0": 0.0, "chunk": 240.0, "area": "south", "origin": [-1500.0, 9200.0], "toc": toc,
            "water": [{"level": WATER, "river": True, "name": "", "cells": wet}], "decks": [], "trees": trees, "huts": [], "streets": {"ul. Zamkowa": [rd(curve(ROAD, False, 12))], "Aleja lipowa": [rd(curve(PATHS["alley"], False, 12))]},
            "chimneys": [], "marks": [], "tracks": [], "places": [], "parapets": [], "stacks": [], "dormers": [], "park": {}, "cars": [], "zebras": [], "dashes": [], "corners": [], "jail": [],
            "stops": [["Tworków: zamek", STOP[0], STOP[1], math.pi]], "houses": [list(h) for h in HOUSES], "church": [list(p) for p in CHURCH]}
    h = json.dumps(head, separators=(",", ":"), ensure_ascii=False).encode(); h += b" " * (-len(h) % 4); out = os.path.join(ROOT, "data", "south.bin")
    with open(out, "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("south.bin: %.1f MB, %d trees, %d water squares, courtyard %.2f, stop %.2f, church %.2f" % (os.path.getsize(out) / 1e6, len(trees), len(wet), hh(0, 5), hh(*STOP), hh(-107, 364)))
    im = np.stack([0.42 + big / 60, 0.55 + big / 60, 0.30 + big / 90], -1)                                                       # the picture for the big map (art/atlas_south.jpg)
    for k, c in (("wood", [.13, .32, .12]), ("farm", [.8, .72, .35]), ("dirt", [.72, .6, .42]), ("pave", [.7, .7, .7]), ("asphalt", [.35, .35, .38]), ("house", [.7, .1, .1])): a = A[k][..., None] / 255.0; im = im * (1 - a) + np.array(c) * a
    im[big < WATER] = [0.2, 0.45, 0.7]; o = Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)); q = ImageDraw.Draw(o)
    for a, b, sz, k in trees: q.ellipse([*P(a - 1.6, b - 1.6), *P(a + 1.6, b + 1.6)], fill=[(30, 90, 30), (120, 160, 80), (20, 60, 40)][k])
    CASTLE = [(-33.9, -16.9), (-30.1, -30.7), (-17.7, -27.1), (-18.9, -23.3), (3.1, -18.6), (26.8, -16.9), (28.7, -6.1), (27.7, 13.7), (13.3, 13.6), (13.5, -2.4), (10.6, -5.1), (-.6, -6.2), (-16.6, -10.4), (-20.6, -8.6), (-25, 9.2), (-16.4, 11.4), (-15.2, 19), (-24.9, 19.8), (-25.2, 30.2), (-38, 30.4), (-37.7, 9.3), (-30.3, -16.3)]
    q.polygon([P(*p) for p in CASTLE], fill=(150, 80, 60), outline=(60, 25, 20)); o.resize((800, 800), Image.LANCZOS).save(os.path.join(ROOT, "art", "atlas_south.jpg"), quality=88)


main()
