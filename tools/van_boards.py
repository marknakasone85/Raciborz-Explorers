#!/usr/bin/env python3
"""Makes scripts/data/van.gd: rooms full of furniture (6 x 6 squares) out of which the red wardrobe has to be slid through the door on the right.
Every one can be solved; how many moves it takes at the least is known. Run: python3 -I tools/van_boards.py"""
import random
from collections import deque
N = 6
rng = random.Random(1108)

def moves(P, S):
    occ = [[False] * N for _ in range(N)]
    for (h, l, line), p in zip(P, S):
        for i in range(l):
            occ[line if h else p + i][p + i if h else line] = True
    for k, (h, l, line) in enumerate(P):
        for d in (-1, 1):
            q = S[k]
            while True:
                e = q - 1 if d < 0 else q + l
                if not 0 <= e < N or occ[line if h else e][e if h else line]:
                    break
                q += d
                yield S[:k] + (q,) + S[k + 1:]

def explore(P, S, cap):
    """all states, and how far each is from an open door"""
    seen = {S}
    todo = deque([S])
    while todo:
        s = todo.popleft()
        for t in moves(P, s):
            if t not in seen:
                seen.add(t)
                if len(seen) > cap:
                    return None
                todo.append(t)
    far = {s: 0 for s in seen if s[0] == N - 2}
    todo = deque(far)
    while todo:
        s = todo.popleft()
        for t in moves(P, s):
            if t not in far:
                far[t] = far[s] + 1
                todo.append(t)
    return far

def room(n):
    occ = set((2, c) for c in (0, 1))
    P, S = [(True, 2, 2)], [0]
    for _ in range(300):
        if len(P) >= n:
            break
        h, l, line = rng.random() < 0.45, rng.choice([2, 2, 2, 3]), rng.randrange(N)
        if h and line == 2:
            continue
        p = rng.randrange(N - l + 1)
        c = [(line, p + i) if h else (p + i, line) for i in range(l)]
        if any(q in occ for q in c):
            continue
        occ.update(c)
        P.append((h, l, line))
        S.append(p)
    return tuple(P), tuple(S)

want = [(4, 6, 6, 9), (9, 11, 8, 11), (14, 20, 9, 12)]
out = [[], [], []]
while any(len(o) < 12 for o in out):
    P, S = room(rng.randint(6, 12))
    far = explore(P, S, 3500)
    if not far:
        continue
    for lv, (a, b, lo, hi) in enumerate(want):
        if len(out[lv]) < 12 and lo <= len(P) <= hi:
            best = [s for s, d in far.items() if a <= d <= b]
            if best:
                s = max(best, key=lambda q: (far[q], q))
                out[lv].append((far[s], [[int(h), l, line, p] for (h, l, line), p in zip(P, s)]))
                break
with open("scripts/data/van.gd", "w") as f:
    f.write("extends RefCounted\n## Rooms full of furniture for van_game.gd, made by tools/van_boards.py: [moves at the least, [[1 lies across or 0 along, how long, which line, where on it]...]]; the first one is the red wardrobe\nconst ROOMS := [\n")
    for o in out:
        f.write("\t[%s],\n" % ", ".join(str([m, q]) for m, q in o))
    f.write("]\n")
print([[m for m, _ in o] for o in out])
