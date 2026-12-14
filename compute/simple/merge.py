#!/usr/bin/env python3
"""Merge res_test.tsv (S 1-20), res_21.tsv (21-45), resB_*.tsv (46-97) and res_spor.tsv into table.csv and table.md."""
import glob, csv, re
from fractions import Fraction
files = ['res_test.tsv', 'res_21.tsv'] + sorted(glob.glob('resB_*.tsv'), key=lambda f: int(re.findall(r'\d+', f)[0]))
S = {}; G = {}; fails = []
for f in files:
    import re as _re
    try: lines = _re.sub(r'\n(?!(S|G|FAIL|DONE|CHECK)\t)', '', open(f).read()).splitlines()
    except FileNotFoundError: continue
    for line in lines:
        p = line.split('\t')
        if p[0] == 'FAIL': fails.append(p)
        elif p[0] == 'S': i = int(p[1]); S[i] = p; G[i] = []
        elif p[0] == 'G': G[int(p[1])].append(p)
rows = []
for i in sorted(S):
    s = S[i]
    for g in G[i]:
        name = s[2] if g[3] == '1' else f"{s[2]}.[{g[3]}]"
        rows.append(dict(i=i, S=s[2], order_S=int(s[3]), J=s[4], J_dec=float(s[5]), Out=int(s[6]), G=name, order_G=int(g[4]),
                         IndQ=int(g[5]), crude=g[6], crude_dec=float(g[7]), sharp=g[8], status=g[9]))
spor = []
for line in re.sub(r'\n(?!(S|G|FAIL|DONE|CHECK)\t)', '', open('res_spor.tsv').read()).splitlines():
    p = line.split('\t')
    if p[0] == 'S': spor.append(dict(S=p[1], order_S=p[2].strip(), J=p[3], J_dec=p[4], Out=p[5], nInd=p[6]))
cols = ['S','order_S','J','J_dec','Out','G','order_G','IndQ','crude','crude_dec','sharp','status']
with open('table.csv','w',newline='') as f:
    w = csv.DictWriter(f, cols, extrasaction='ignore'); w.writeheader(); w.writerows(rows)
with open('table_sporadic.csv','w',newline='') as f:
    w = csv.DictWriter(f, ['S','order_S','J','J_dec','Out','nInd']); w.writeheader(); w.writerows(spor)
bad = [r for r in rows if not r['status'].startswith('COVERED')]
with open('table.md','w') as f:
    f.write('# Almost simple groups: Theorem A coverage\n\n')
    f.write('Out = |Out(S)|. IndQ = |Ind(G/S)|. crude = |Ind(G/S)|(J(S)-1). sharp is computed only when crude >= 1. G = S.[X] means G/S is X (StructureDescription).\n\n')
    f.write(f'## NOT covered ({len(bad)})\n\n')
    if bad:
        f.write('| S | G | |G| | IndQ | crude | sharp | status |\n|---|---|---|---|---|---|---|---|\n')
        for r in bad: f.write(f"| {r['S']} | {r['G']} | {r['order_G']} | {r['IndQ']} | {r['crude_dec']:.4f} | {r['sharp']} | {r['status']} |\n")
    else: f.write('None.\n')
    f.write(f'\n## Failures (not computed)\n\n' + ('\n'.join(' '.join(x) for x in fails) or 'None') + '\n')
    f.write('\n## Simple groups S\n\n| S | |S| | J(S) | decimal | |Out| |\n|---|---|---|---|---|\n')
    for i in sorted(S):
        s = S[i]; f.write(f"| {s[2]} | {s[3]} | {s[4]} | {float(s[5]):.6f} | {s[6]} |\n")
    f.write('\n## Sporadic (table of marks)\n\n| S | |S| | J(S) | decimal | |Out| | |Ind(S)| |\n|---|---|---|---|---|---|\n')
    for s in spor: f.write(f"| {s['S']} | {s['order_S']} | {s['J']} | {float(s['J_dec']):.6f} | {s['Out']} | {s['nInd']} |\n")
    f.write('\n## All almost simple groups\n\n| S | G | |G| | IndQ | crude | sharp | status |\n|---|---|---|---|---|---|---|\n')
    for r in rows: f.write(f"| {r['S']} | {r['G']} | {r['order_G']} | {r['IndQ']} | {r['crude_dec']:.4f} | {r['sharp']} | {r['status']} |\n")
print(len(S), 'simple groups', len(rows), 'rows', len(bad), 'not covered', len(fails), 'fails')
