"""GDScript can't infer a type with := from an untyped value: loads the game again and again and writes ': Variant =' (or the obvious type) where it complains. python3 -I tests/typefix.py"""
import re, subprocess, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
for i in range(12):
    t = subprocess.run(['tests/game.pl', '25', '--headless', '--path', '.', '--', '--test=tour', '--at=a,-6,44,0'], capture_output=True, text=True)
    t = t.stdout + t.stderr
    hits = set(re.findall(r'Cannot infer the type of "(\w+)" variable.*?\n.*?\(res://([\w/]+\.gd):(\d+)\)', t))
    if not hits:
        print('\n'.join(l for l in t.split('\n') if 'ERROR' in l and 'RID' not in l or 'RESULT' in l or ('gd:' in l and 'reload' in l))[:1500]); break
    for v, f, n in hits:
        L = open(f).read().split('\n'); k = int(n) - 1
        kind = 'float' if re.search(r'lerpf|clampf|absf|sin\(|\* 0\.|/ ', L[k]) and 'Vector' not in L[k] else 'Variant'
        L[k] = re.sub(r'var %s :=' % v, 'var %s: %s =' % (v, kind), L[k], count=1); open(f, 'w').write('\n'.join(L)); print(f, n, L[k].strip()[:110])
