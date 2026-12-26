#!/usr/bin/env python3
"""data/north.bin: the woods in the north, 1.2 km across (asked: "build the Łężczok bird hide and the little railway"): the Łężczok reserve with four of its eight ponds
   and the alley between them in the west, the narrow-gauge station of Rudy with a loop of track through the forest in the east. In truth they're some 15 km apart, and the ground here
   is made up; what's in it is as people describe it. x = east, z = south, y = metres. The same kind of file as centre.bin and east.bin.
       /opt/anaconda3/bin/python3 -I tools/north.py          (numpy, scipy, pillow; about 5 s; then --import)"""
import io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, CELL, HALF, PX = 401, 3.0, 600.0, 2048
WATER = 2.6
rng = np.random.default_rng(1899); r = random.Random(1957)
PONDS = {"Brzeziniak": (-350, -112, 165, 130), "Grabowiec": (-345, 196, 172, 122), "Salm": (-95, -232, 78, 66), "Babiczak": (-70, 312, 92, 80), "forest": (392, 0, 46, 34)}
ALLEY = [(-20, 62), (-110, 54), (-200, 46), (-300, 44), (-400, 44), (-500, 48), (-560, 46)]
TRACK = [(262, 100), (262, 40), (262, -40), (276, -130), (322, -218), (400, -268), (478, -250), (528, -172), (542, -72), (530, 30), (522, 120), (488, 206), (410, 252), (332, 232), (282, 172)]
ROAD = [(62, -600), (58, -400), (66, -200), (60, -40), (58, 100), (66, 300), (60, 600)]
SPUR = [(60, -6), (120, 4), (180, 18), (214, 30)]
PATHS = {"tower": [(-200, 46), (-206, 30), (-212, 14)], "hide": [(-236, 45), (-240, 66), (-243, 84)], "yard": [(214, 30), (236, 34), (252, 36)], "to the reserve": [(58, 60), (20, 62), (-20, 62)],
         "crossing": [(214, 30), (226, -60), (252, -104), (296, -96), (340, -50), (372, -40)], "paproc": [(372, -40), (400, -120), (404, -200), (410, -258)], "stanica": [(372, -40), (430, 60), (480, 130), (500, 168)],
         "south": [(372, -40), (392, 90), (404, 180), (411, 252), (414, 330), (330, 392), (200, 330), (150, 180), (190, 60), (214, 34)],
         "salm": [(-110, 54), (-104, -40), (-98, -150)], "babiczak": [(-110, 54), (-96, 140), (-84, 222)]}
STATION = (228, 40)


def curve(pts, closed=False, step=2.0):
    p = np.array(pts, float); n = len(p); out = []
    for i in range(n if closed else n - 1):
        a, b, c, d = (p[(i + k) % n] if closed else p[min(max(i + k, 0), n - 1)] for k in (-1, 0, 1, 2)); m = max(2, int(np.hypot(*(c - b)) / step))
        for t in np.arange(m) / m: out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    if not closed: out.append(p[-1])
    return np.array(out)


def smooth(sig, amp):
    a = ndimage.gaussian_filter(rng.standard_normal((N, N)), sig, mode="reflect"); return a / a.std() * amp


def shore(x, z, k):                                                   # less than 1 inside a pond; its edge is never quite round
    cx, cz, rx, rz = PONDS[k]; a = np.arctan2((z - cz) / rz, (x - cx) / rx)
    return np.hypot((x - cx) / rx, (z - cz) / rz) / (1 + 0.05 * np.sin(3 * a + len(k)) + 0.035 * np.sin(5 * a + 2 * len(k)))


def main():
    g = np.arange(N) * CELL - HALF; x, z = np.meshgrid(g, g)
    y = 6.2 + smooth(28, 1.3) + smooth(9, 0.35) + 0.010 * np.clip(x, 0, 600)
    near = np.minimum.reduce([shore(x, z, k) for k in PONDS])
    flat = np.clip((1.7 - near) / 0.5, 0, 1); y = y * (1 - flat) + 4.3 * flat                                   # low meadows and dikes round the ponds
    for k in PONDS:
        q = shore(x, z, k); w = np.clip((1.035 - q) / 0.07, 0, 1); y = y * (1 - w) + (WATER - 1.5) * w
    y = ndimage.gaussian_filter(y, 0.7)
    def lay_(line, width, soft, sm):                                   # a way: its own gentle slope
        im = Image.new("L", (N, N)); ImageDraw.Draw(im).line([((a + HALF) / CELL, (b + HALF) / CELL) for a, b in line], fill=255, width=width)
        w = np.clip(ndimage.gaussian_filter(np.asarray(im) / 255.0, soft) * 1.7, 0, 1); return w * (near > 1.04), ndimage.gaussian_filter(y, sm)
    for line in [ALLEY, ROAD, SPUR] + list(PATHS.values()): w, s = lay_(curve(line), 3, 1.1, 4); y = y * (1 - w) + s * w
    tr = curve(TRACK, True, 1.0); hh = lambda f, a, b: float(ndimage.map_coordinates(f, [[(b + HALF) / CELL], [(a + HALF) / CELL]], order=1)[0])
    prof = ndimage.gaussian_filter1d([hh(y, a, b) for a, b in tr], 42, mode="wrap"); prof += (prof.mean() - prof) * 0.25                                   # the line climbs and falls very gently
    d = np.full((N, N), 1e9); lev = np.zeros((N, N))
    for (a, b), h in zip(tr, prof):
        i0, j0 = int((a + HALF) / CELL), int((b + HALF) / CELL)
        for j in range(max(0, j0 - 7), min(N, j0 + 8)):
            for i in range(max(0, i0 - 7), min(N, i0 + 8)):
                e = math.hypot(g[i] - a, g[j] - b)
                if e < d[j, i]: d[j, i] = e; lev[j, i] = h
    w = np.clip((15 - d) / 9, 0, 1); w = w * w * (3 - 2 * w); y = y * (1 - w) + lev * w
    sx, sz = STATION; h = hh(y, 262, 40); w = np.clip(1.7 - np.maximum(np.abs(x - sx - 8) / 34, np.abs(z - sz) / 46), 0, 1); y = np.where(d > 6, y * (1 - w) + h * w, y)          # the station's yard
    y = y.astype("<f4")
    s = PX / (2 * HALF); P = lambda a, b: ((a + HALF) * s, (b + HALF) * s)
    L = {k: Image.new("L", (PX, PX)) for k in ("asphalt", "cobble", "dirt", "pave", "farm", "wood", "allot", "yard", "rail", "house")}; D = {k: ImageDraw.Draw(v) for k, v in L.items()}
    big = np.asarray(Image.fromarray(y).resize((PX, PX), Image.BILINEAR)); gp = (np.arange(PX) + 0.5) / s - HALF; X, Z = np.meshgrid(gp, gp)
    nb = np.minimum.reduce([shore(X, Z, k) for k in PONDS]); n0 = ndimage.gaussian_filter(rng.standard_normal((PX, PX)), 42); n0 /= n0.std()
    L["wood"] = Image.fromarray(np.where((nb > 1.13 + 0.05 * n0) & (n0 > -1.25), 255, 0).astype(np.uint8)); D["wood"] = ImageDraw.Draw(L["wood"])
    farm = [[(96, 330), (240, 330), (250, 560), (100, 560)], [(90, -560), (230, -560), (220, -330), (100, -320)], [(-40, -560), (30, -560), (30, -380), (-60, -390)]]
    for f in farm: q = [P(*p) for p in f]; D["wood"].polygon(q, fill=0); D["farm"].polygon(q, fill=255)
    for a, b, rad in [(236, 40, 62), (372, -40, 26), (410, -262, 24), (502, 176, 24), (-555, 46, 28), (60, 60, 26), (-206, 20, 16), (-236, 0, 30)]: D["wood"].ellipse([*P(a - rad, b - rad), *P(a + rad, b + rad)], fill=0)
    def line(k, pts, wd, col=255):
        q = [P(*p) for p in pts]; D[k].line(q, fill=col, width=max(1, int(wd * s)))
        for a, b in q[::3] + [q[-1]]: D[k].ellipse([a - wd * s / 2, b - wd * s / 2, a + wd * s / 2, b + wd * s / 2], fill=col)
    for pts, wd in [(curve(ROAD), 13), (curve(SPUR), 11), (curve(ALLEY), 8), (tr, 7.5)] + [(curve(p), 5) for p in PATHS.values()]: line("wood", pts, wd, 0); line("farm", pts, wd, 0)
    line("asphalt", curve(ROAD), 6.4); line("asphalt", curve(SPUR), 5.4); D["asphalt"].ellipse([*P(204, 20), *P(224, 40)], fill=255)
    line("dirt", curve(ALLEY), 3.4)
    for p in PATHS.values(): line("dirt", curve(p), 2.2)
    line("rail", tr, 3.2); D["pave"].rectangle([*P(218, 8), *P(258.6, 72)], fill=255); D["rail"].rectangle([*P(259, -30), *P(265.5, 100)], fill=255)
    for a, b, wx, wz in [(410, -262, 14, 5), (505, 176, 5, 14)]: D["pave"].ellipse([*P(a - wx, b - wz), *P(a + wx, b + wz)], fill=255)
    for a, b, wx, wz in [(STATION[0], STATION[1], 5.5, 13), (232, 84, 7, 13), (-572, 52, 5, 7)]: D["house"].rectangle([*P(a - wx, b - wz), *P(a + wx, b + wz)], fill=255)
    bl = lambda k, q: L[k].filter(ImageFilter.GaussianBlur(q)); zero = Image.new("L", (PX, PX))
    pics = [Image.merge("RGB", [bl("asphalt", 1.0), bl("cobble", 1.0), bl("dirt", 1.6)]), Image.merge("RGB", [bl("pave", 1.0), bl("farm", 1.4), bl("wood", 3.0)]), Image.merge("RGB", [zero, zero, bl("rail", 1.2)]), L["house"]]
    A = {k: np.asarray(v) for k, v in L.items()}; at = lambda k, a, b: A[k][min(PX - 1, int((b + HALF) * s)), min(PX - 1, int((a + HALF) * s))]
    trees, used = [], set()
    OAK = (-300.0, 63.0)
    def tree(a, b, size, kind, gap):
        k = (int(a // gap), int(b // gap))
        if k in used or max(at("asphalt", a, b), at("dirt", a, b), at("pave", a, b), at("rail", a, b), at("farm", a, b), at("house", a, b)) > 40 or float(min(shore(a, b, q) for q in PONDS)) < 1.045 or math.hypot(a - OAK[0], b - OAK[1]) < 17 or math.hypot(a + 236, b) < 27: return
        if a > 215 and np.min(np.hypot(tr[::3, 0] - a, tr[::3, 1] - b)) < 4.6: return
        used.add(k); trees.append([round(a, 1), round(b, 1), round(size, 2), kind])
    al = curve(ALLEY, False, 9.0)                                      # the alley: old trees on both sides
    for i in range(1, len(al) - 1):
        t = al[i + 1] - al[i - 1]; t /= np.hypot(*t)
        for e in (-4.6, 4.6): tree(al[i][0] - t[1] * e, al[i][1] + t[0] * e, r.uniform(1.0, 1.3), 0, 4.0)
    for i in range(15000):
        a, b = r.uniform(-594, 594), r.uniform(-594, 594)
        if at("wood", a, b) > 128: tree(a, b, r.uniform(0.75, 1.25), r.choice([0, 0, 1, 2, 2]) if a > 0 else r.choice([0, 0, 0, 1, 1, 2]), 7.4)
    for i in range(260): a, b = r.uniform(-594, 594), r.uniform(-594, 594); tree(a, b, r.uniform(0.6, 0.95), r.choice([0, 1]), 15.0)
    wet = [[int(i), int(j)] for j, i in np.argwhere(np.minimum.reduce([y[:-1, :-1], y[1:, :-1], y[:-1, 1:], y[1:, 1:]]) < WATER + 0.05)]
    blob, toc = io.BytesIO(), {}
    def store(name, data): toc[name] = [blob.tell(), len(data)]; blob.write(data)
    store("ground", y.tobytes())
    for i, im in enumerate(pics): f = io.BytesIO(); im.save(f, "PNG", optimize=True); store("pic%d" % i, f.getvalue())
    rd = lambda c: [[round(float(a), 1), round(float(b), 1)] for a, b in c]
    head = {"half": HALF, "cell": CELL, "n": N, "h0": 180.0, "e0": 0.0, "n0": 0.0, "chunk": 240.0, "area": "north", "origin": [3000.0, -4600.0], "toc": toc,
            "water": [{"level": WATER, "river": True, "name": "", "cells": wet}], "decks": [], "trees": trees, "huts": [], "streets": {"Aleja Husarii Polskiej": [rd(curve(ALLEY, False, 12))], "ul. Szkolna": [rd(curve(SPUR, False, 12))], "Droga leśna": [rd(curve(ROAD, False, 12))]},
            "chimneys": [], "marks": [], "tracks": [], "places": [], "parapets": [], "stacks": [], "dormers": [], "park": {}, "cars": [], "zebras": [], "dashes": [rd(curve(ROAD, False, 12))], "corners": [], "jail": [],
            "stops": [["Łężczok", 52.6, 66.0, math.pi / 2], ["Rudy: kolejka", 206.0, 17.6, 0.0]], "rail": [[round(float(a), 2), round(float(h), 3), round(float(b), 2)] for (a, b), h in zip(tr[::2], prof[::2])], "ponds": {k: list(v) for k, v in PONDS.items()}, "oak": list(OAK)}
    h = json.dumps(head, separators=(",", ":"), ensure_ascii=False).encode(); h += b" " * (-len(h) % 4); out = os.path.join(ROOT, "data", "north.bin")
    with open(out, "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("north.bin: %.1f MB, %d trees, %d water squares, track %d m from %.1f to %.1f high, steepest %.1f%%, alley %.1f, station %.1f" % (os.path.getsize(out) / 1e6, len(trees), len(wet), len(tr), prof.min(), prof.max(), 100 * np.abs(np.diff(prof)).max(), hh(y, -300, 44), hh(y, *STATION)))
    if True:                                                          # the picture for the big map (art/atlas_north.jpg)
        im = np.stack([0.42 + big / 60, 0.55 + big / 60, 0.30 + big / 90], -1)
        for k, c in (("wood", [.13, .32, .12]), ("farm", [.8, .72, .35]), ("dirt", [.72, .6, .42]), ("pave", [.7, .7, .7]), ("asphalt", [.35, .35, .38]), ("rail", [.45, .25, .15]), ("house", [.7, .1, .1])): a = A[k][..., None] / 255.0; im = im * (1 - a) + np.array(c) * a
        im[big < WATER] = [0.2, 0.45, 0.7]; o = Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)); q = ImageDraw.Draw(o)
        for a, b, sz, k in trees: q.ellipse([*P(a - 1.6, b - 1.6), *P(a + 1.6, b + 1.6)], fill=[(30, 90, 30), (120, 160, 80), (20, 60, 40)][k])
        o.resize((800, 800), Image.LANCZOS).save(os.path.join(ROOT, "art", "atlas_north.jpg"), quality=88)


main()
