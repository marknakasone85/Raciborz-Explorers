#!/usr/bin/env python3
"""Polish voices from people in Racibórz (asked, 31 December 2026: "I can have some locals record voices from a script").
   python3 -I tools/voices.py script     everything that's said in the game, by who says it -> voices/scenariusz.html, voices/scenariusz.pdf, voices/lines.json (again after changing any Polish line)
   python3 -I tools/voices.py cut        material/voices/*.m4a (mp3, wav...) -> data/voices/*.mp3: finds every line in the recordings by itself, says what's missing and what sounded different
   python3 -I tools/voices.py missing    who hasn't been recorded yet
A recording is called after whoever speaks in it ("Pani Zofia.m4a"; more than one file is fine: "Lektor 1.m4a"). Needs ffmpeg, whisper-cli and its large model. Afterwards: godot --headless --path . --import
The game finds a recording by the Polish text itself (autoload/sfx.gd voice_of), so a changed line is silent until it's been said again."""
import difflib, glob, hashlib, html, json, os, re, subprocess, sys, tempfile, unicodedata

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(HERE)
OUT, IN = "data/voices", "material/voices"
MODEL = os.path.expanduser("~/models/whisper/ggml-large-v3-turbo.bin")
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
S = r'"((?:[^"\\]|\\.)*)"'
# who's speaking where the code only gives a title
TITLES = {"Nurkowanie po krążki": "beata", "Zegar pana Wincentego": "wincenty", "Kanały i zasuwy": "ewa", "Dyżur przeciwpowodziowy": "adam", "Liczenie ptaków": "kasia", "Rowerem po zaporze": "wiktor", "Labirynt": "stefan", "Mini zoo": "ania", "Biała Dama": "klementyna", "Zabawa w chowanego": "klementyna", "Wyścig pływacki": "tomek", "Ścigamy się!": "nela", "Na fali": "igor", "Liście lilii": "hania", "Gramy w klasy!": "zuzia", "Gramy w berka!": "antek",
          "Parowóz pana Ksawerego": "ksawery", "Ranczo pani Ruty": "ruta", "Dźwig pani Wioli": "wiola", "Mosty z zapałek pana Leszka": "leszek", "Kolorowe szkła pani Weroniki": "weronika", "Teatrzyk pana Gustawa": "gustaw", "Cegły pani Cecylii": "cecylia",
          "Obchód z latarnią": "baltazar", "Stragan rybny pani Haliny": "halina", "Czytanie trzęsień ziemi": "jerzy", "Nocne niebo": "jerzy", "Pan Zenek": "zenek", "Pani Bronia": "bronia", "Pani Renata": "renata"}


def key(t):
    return hashlib.md5(t.strip().encode()).hexdigest()[:12]


def lines():
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, "l.json")
        subprocess.run(["godot", "--headless", "--path", ".", "-s", "tools/voice_lines.gd", "--", f], capture_output=True)
        d = json.load(open(f))
    L, names = d["lines"], d["names"]
    by_name = {v["name"]: k for k, v in names.items()}
    for f in sorted(glob.glob("scripts/*.gd")):                                      # and what's written in the code itself, if there's no number to fill in
        s = open(f, encoding="utf8").read()
        for m in re.finditer(r'\.(say|ask)\(\s*(\[[^\]]*\]|"[^"]*"|[^,\[]+),\s*\[' + S + r',\s*' + S + r'\]', s):
            en, pl = (x.replace('\\"', '"').replace("\\n", "\n") for x in (m.group(3), m.group(4)))
            if "%" in pl:
                continue
            t = re.findall(S, m.group(2)); who = by_name.get(t[-1]) if t else None
            who = who or (TITLES.get(t[-1]) if t else None)
            if who:
                L.append([who, "code:" + os.path.basename(f), en, pl])
    whose = {}
    for who, where, en, pl in L:
        whose.setdefault(pl.strip(), set()).add(who)
    L = [q for q in L if len(whose[q[3].strip()]) == 1]                              # ("Dzień dobry!" is said by half the town: that can't be one person's voice)
    seen, out = set(), []
    for who, where, en, pl in L:
        if (who, pl) not in seen and pl.strip() and "%" not in pl:
            seen.add((who, pl)); out.append({"who": who, "where": where, "en": en, "pl": pl, "id": key(pl)})
    for w, n in {"krysia": "Pani Krysia", "dorota": "Pani Dorota", "edek": "Pan Edek"}.items():
        names.setdefault(w, {"name": n, "old": False, "kid": False, "she": n.startswith("Pani"), "where": "w piekarni" if w == "krysia" else "", "does": ""})
    names["narrator"] = {"name": "Lektor", "old": False, "kid": False, "she": False, "where": "", "does": "opowiada i objaśnia gry"}
    return out, names


def script():
    L, names = lines(); by = {}
    for l in L:
        by.setdefault(l["who"], []).append(l)
    order = sorted([w for w in by if w != "narrator"], key=lambda w: (names[w]["kid"], names[w]["name"].split()[-1])) + ["narrator"]
    os.makedirs("voices", exist_ok=True)
    json.dump({"names": {w: names[w] for w in order}, "lines": [l for w in order for l in by[w]]}, open("voices/lines.json", "w", encoding="utf8"), ensure_ascii=False, indent=1)
    e = html.escape; h = []; toc = []
    for i, w in enumerate(order):
        n, q = names[w], by[w]
        kind = "dziecko" if n["kid"] else ("lektor lub lektorka" if w == "narrator" else ("starsza pani" if n["she"] else "starszy pan") if n["old"] else ("kobieta" if n["she"] else "mężczyzna"))
        mins = max(1, round(sum(len(l["pl"].split()) for l in q) / 110 + len(q) * 0.05))
        toc.append("<tr><td>☐</td><td><b>%s</b></td><td>%s</td><td>%d</td><td>ok. %d min</td><td></td></tr>" % (e(n["name"]), kind, len(q), mins))
        rows = "".join("<li>%s</li>" % e(l["pl"]) for l in q)
        h.append('<section class="%s"><h2>%s</h2><p class="who">%s%s%s · nazwa pliku: <b>%s</b></p><ol>%s</ol></section>' % ("long" if len(q) > 14 else "", e(n["name"]), kind, ", " + e(n["where"]) if n["where"] else "", ", " + e(n["does"]) if n["does"] else "", e(n["name"]), rows))
    page = open("tools/scenariusz.html", encoding="utf8").read().replace("{{TOC}}", "\n".join(toc)).replace("{{PEOPLE}}", "\n".join(h)).replace("{{N}}", str(len(L))).replace("{{WHO}}", str(len(order)))
    open("voices/scenariusz.html", "w", encoding="utf8").write(page)
    if os.path.exists(CHROME):
        with tempfile.TemporaryDirectory() as t:
            subprocess.run([CHROME, "--headless", "--disable-gpu", "--no-pdf-header-footer", "--user-data-dir=" + t, "--print-to-pdf=" + os.path.abspath("voices/scenariusz.pdf"), "file://" + os.path.abspath("voices/scenariusz.html")], capture_output=True, timeout=90)
    print("%d lines, %d voices; %d of them the narrator's" % (len(L), len(order), len(by["narrator"])))


def plain(t):
    return re.sub(r"[^a-z0-9 ]", " ", unicodedata.normalize("NFKD", t.lower().replace("ł", "l")).encode("ascii", "ignore").decode()).split()


def heard(f, tmp):
    """the words in a recording: [word, from, to]"""
    wav = os.path.join(tmp, "a.wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f, "-ac", "1", "-ar", "16000", wav], check=True)
    subprocess.run(["whisper-cli", "-m", MODEL, "-l", "pl", "-f", wav, "-ml", "1", "-sow", "-oj", "-of", os.path.join(tmp, "a"), "-np"], capture_output=True, check=True)
    out = []
    for s in json.load(open(os.path.join(tmp, "a.json"), encoding="utf8", errors="replace"))["transcription"]:
        for p in plain(s["text"]):
            out.append([p, s["offsets"]["from"] / 1000, s["offsets"]["to"] / 1000])
    return out


def find(line, words):
    """where it's said best; said twice, the second time counts"""
    want = plain(line); n = len(want); best = (0.0, None); joined = "".join(want); bag = set(want)
    for a in range(len(words)):
        if words[a][0][:2] != want[0][:2] and not (a and words[a][0] in bag):
            continue
        for m in {n, n - 1, n + 1, max(1, int(n * 0.85)), int(n * 1.15) + 1}:
            w = words[a:a + m]
            if len(w) < m or m < 1:
                continue
            r = difflib.SequenceMatcher(None, joined, "".join(x[0] for x in w), autojunk=False)
            if r.real_quick_ratio() + 0.02 < best[0]:
                continue
            q = r.ratio()
            if q > best[0] + 0.02 or q > best[0] - 0.04 and best[1] and w[0][1] > best[1][1] + 0.5:
                best = (max(q, best[0]) if q > best[0] - 0.04 else q, (w[0][1], w[0][1], w[-1][2]))
    return best


def quiet(f, a, b):
    """the edges of what's said, moved out to where it's really silent"""
    r = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(max(0, a - 0.6)), "-t", str(b - a + 1.4), "-i", f, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"], capture_output=True).stdout
    import array
    x = array.array("h", r[:len(r) // 2 * 2]); w = 320
    e = [sum(abs(v) for v in x[i:i + w]) / w for i in range(0, len(x) - w, w)]
    if not e:
        return a, b
    low = sorted(e)[len(e) // 10] * 2.5 + max(e) * 0.02; o = max(0, a - 0.6); i = int((a - o) / 0.02); j = min(len(e) - 1, int((b - o) / 0.02))
    while i < j and e[i] < low: i += 1
    while i > 0 and any(v > low for v in e[max(0, i - 6):i]): i -= 1
    while j > i and e[j] < low: j -= 1
    while j < len(e) - 1 and any(v > low for v in e[j + 1:j + 8]): j += 1
    return o + max(0, i * 0.02 - 0.05), o + j * 0.02 + 0.14


def cut():
    d = json.load(open("voices/lines.json", encoding="utf8")); os.makedirs(OUT, exist_ok=True); got = 0; bad = []
    files = [f for f in sorted(glob.glob(IN + "/*")) if f.lower().endswith((".m4a", ".mp3", ".wav", ".aac", ".ogg", ".opus", ".mp4", ".mov", ".3gp", ".flac"))]
    if not files:
        sys.exit("Nothing in %s yet." % IN)
    who_of = lambda f: next((w for w in sorted(d["names"], key=lambda w: -len(d["names"][w]["name"])) if "".join(plain(os.path.splitext(os.path.basename(f))[0])).startswith("".join(plain(d["names"][w]["name"])))), None)
    for w in d["names"]:
        mine = [f for f in files if who_of(f) == w]
        if not mine:
            continue
        with tempfile.TemporaryDirectory() as t:
            said = [(f, heard(f, t)) for f in mine]
        for l in [l for l in d["lines"] if l["who"] == w]:
            (q, at), f = max(((find(l["pl"], words), f) for f, words in said), key=lambda k: k[0][0])
            if at is None or q < 0.72:
                bad.append("%s: not found: %s" % (d["names"][w]["name"], l["pl"])); continue
            a, b = quiet(f, at[0], at[2])
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", "%.2f" % a, "-t", "%.2f" % (b - a), "-i", f, "-ac", "1", "-ar", "32000", "-af", "highpass=f=80,afftdn=nr=8:nf=-45,loudnorm=I=-18:TP=-2:LRA=7,afade=t=in:d=0.02,areverse,afade=t=in:d=0.06,areverse",
                            "-map_metadata", "-1", "-c:a", "libmp3lame", "-b:a", "64k", "%s/%s.mp3" % (OUT, l["id"])], check=True)
            got += 1
            if q < 0.88:
                bad.append("%s: listen to it (%d %%): %s  %s/%s.mp3" % (d["names"][w]["name"], q * 100, l["pl"], OUT, l["id"]))
    for f in files:
        if who_of(f) is None:
            bad.append("%s: nobody's called that in the game" % f)
    print("\n".join(bad)); print("%d lines cut, %d to look at" % (got, len(bad)))


def missing():
    d = json.load(open("voices/lines.json", encoding="utf8"))
    for w in d["names"]:
        q = [l for l in d["lines"] if l["who"] == w]; n = sum(os.path.exists("%s/%s.mp3" % (OUT, l["id"])) for l in q)
        if n < len(q):
            print("%-22s %d of %d" % (d["names"][w]["name"], n, len(q)))


{"script": script, "cut": cut, "missing": missing}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: print(__doc__))()
