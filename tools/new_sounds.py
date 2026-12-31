#!/usr/bin/env python3
"""Recordings the owner has downloaded -> into the game: material/new_sounds/* -> data/sounds/ (cut into single barks and splashes, or made to go round without a seam; as loud as the others)
   python3 -I tools/new_sounds.py          afterwards: godot --headless --path . --import, tests/game.pl 100 --headless --audio-driver Dummy --path . -- --test=sounds --sound, and a line in SOUNDS.md for each
What a file is, is read from its name (Pixabay's names say it: "dog-barking-70772.mp3"). autoload/sfx.gd takes as many of each as there are. Pixabay asks programs not to download: a person does it."""
import os, re, subprocess, sys
import numpy as np
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(HERE)
IN, OUT, R = "material/new_sounds", "data/sounds", 32000
# words in the name, what it becomes, how many cuts at most (0: one long piece that goes round), the longest one (s), how loud (dB, the loudest tenth of a second)
KINDS = [(r"splash|dive|jump-?in", "splash", 4, 2.2, -9), (r"swimming|indoor-?pool|pool", "pool", 0, 40, -15), (r"giggl|laugh", "giggle", 5, 2.2, -9), (r"child|kids|playground", "kids", 0, 45, -14), (r"dog|bark", "dog", 4, 2.2, -10),
         (r"duck|quack|mallard", "duck", 4, 1.8, -12), (r"pigeon|dove|cooing", "pigeon", 4, 2.5, -13), (r"bicycle|bike-?bell|bell-?ring", "bikebell", 2, 1.6, -7.5), (r"bee|hive|buzz", "bees", 0, 25, -17), (r"cricket|grasshopper", "crickets", 0, 40, -18),
         (r"frog|toad", "frogs", 0, 40, -15), (r"ping|pong|table-?tennis", "pong", 6, 0.35, -12), (r"meow|miau|kitten|cat-", "meow", 3, 1.8, -12), (r"purr", "purr", 1, 5.0, -15), (r"whistle", "whistle", 2, 1.3, -11), (r"applause|clap", "clap", 3, 3.5, -12)]


SHORTEST = {"splash": 0.8, "giggle": 0.7, "bikebell": 0.6, "pigeon": 0.65, "meow": 0.5, "dog": 0.3}          # (shorter than that it's only the end of one)


def load(f):
    return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-ac", "1", "-ar", str(R), "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).astype(np.float64)


def level(x, db):
    w = min(len(x), R // 10); c = np.cumsum(np.concatenate([[0], x ** 2]))
    x = x * 10 ** (db / 20) / np.sqrt(((c[w:] - c[:-w]) / w).max() + 1e-12)
    return np.where(np.abs(x) > 0.7, np.sign(x) * (0.7 + 0.25 * np.tanh((np.abs(x) - 0.7) / 0.25)), x)


def cuts(x, most, long):
    """the loudest things in it that stand apart from each other"""
    w = 320; n = len(x) // w; e = np.sqrt(np.mean(x[:n * w].reshape(n, w) ** 2, axis=1)); on = e > max(e.max() * 0.07, np.percentile(e, 20) * 2.2)
    out = []; i = 0; gap = 14 if long > 0.5 else 5
    while i < n:
        if on[i]:
            j = k = i
            while j < n and j - k <= gap and (j - i) * w < long * R:
                k = j if on[j] else k; j += 1
            if (k - i + 1) * w > 0.05 * R:
                out.append((e[i:k + 1].max(), max(0, i * w - 200), min(len(x), (k + 1) * w + int(0.10 * R))))
            i = j
        i += 1
    for _, a, b in sorted(sorted(out, reverse=True)[:most], key=lambda q: q[1]):
        y = x[a:b].copy(); m = min(len(y) // 3, int(0.08 * R)); y[-m:] *= np.linspace(1, 0, m) ** 2; y[:64] *= np.linspace(0, 1, 64); yield y


def ring(x, long):
    over = int(1.5 * R); n = min(len(x) - over - int(0.4 * R), int(long * R))
    if n < 4 * R:
        return None
    a = int(0.3 * R) if len(x) < n + over + R * 4 else int(2 * R); a = min(a, len(x) - n - over); y = x[a:a + n + over]; k = np.linspace(0, 1, over)
    o = y[:n].copy(); o[:over] = y[:over] * np.sqrt(k) + y[n:n + over] * np.sqrt(1 - k); return o


def save(name, x, mp3):
    p = "%s/%s.%s" % (OUT, name, "mp3" if mp3 else "wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact"] + (["-c:a", "libmp3lame", "-b:a", "96k"] if mp3 else ["-c:a", "pcm_s16le"]) + [p], input=x.astype(np.float32).tobytes(), check=True)
    print("   %-14s %5.2f s" % (os.path.basename(p), len(x) / R))


have = {}
for f in sorted(os.listdir(IN)) if os.path.isdir(IN) else []:
    if not f.lower().endswith((".mp3", ".wav", ".ogg", ".m4a", ".flac")):
        continue
    k = next((q for q in KINDS if re.search(q[0], f.lower().replace("_", "-").replace(" ", "-"))), None)
    print(f, "->", k[1] if k else "?  I can't tell from its name what it is")
    if k:
        have.setdefault(k[1], [k, []])[1].append(f)
for name, (k, files) in have.items():
    n = 0; old = [q for q in os.listdir(OUT) if re.fullmatch(name + r"_\d+\.(wav|mp3)(\.import)?", q)]
    made = []
    for f in files:
        x = load(os.path.join(IN, f))
        for y in ([ring(x, k[3])] if k[2] == 0 else cuts(x, k[2], k[3])):
            if y is not None and n < (1 if k[2] == 0 else 8) and len(y) > SHORTEST.get(name, 0.0) * R:
                made.append((n, y)); n += 1
    if len(made) == 1 and k[2] > 1:                                  # (one alone gets boring: the same a little deeper, and a little higher)
        y = made[0][1]; made += [(i + 1, np.interp(np.arange(0, len(y) - 1, f), np.arange(len(y)), y)) for i, f in enumerate((0.90, 1.11))]
    if made:
        for q in old:
            os.remove(os.path.join(OUT, q))
        for i, y in made:
            save("%s_%d" % (name, i), level(y, k[4]), k[2] == 0)
    else:
        print("  ", name, ": too short, or nothing in it")
if not have:
    print("Nothing in %s yet." % IN)
