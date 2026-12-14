"""Compare the cluster output (out/*.tsv) with the quoted data used by the proof.

cm_*.tsv     ClassicalMaximals: order, classes, distinct maximal orders, smallest index, sigma bound on J-1
native_*.tsv GAP's own MaximalSubgroupClassReps and AutomorphismGroup for small groups
Quoted data: ideas/as_bounds/families.py (orders, m1 from Kleidman-Liebeck 5.2.A, |Out| from 5.1.A,
             C from Garonzi-Margolis Table 3).
"""
import sys, glob, re
from fractions import Fraction
sys.path.insert(0, '../../ideas/as_bounds')
from families import C_CLASSICAL, order_classical, out_classical, m1_classical
from common import factor, tau, omega, prime_power


def rows(pattern):
    for fn in sorted(glob.glob(pattern)):
        text = open(fn).read().replace('\\\n', '')
        for line in text.splitlines():
            yield line.split('\t')


cm, fails = {}, []
for r in rows('out/cm_*.tsv'):
    if r[0] == 'R':
        t, n, q = r[1], int(r[2]), int(r[3])
        cm[(t, n, q)] = dict(order=int(r[4]), classes=int(r[5]), distinct=int(r[6]), m1=int(r[7]), JB=Fraction(r[8]),
                             ords=[int(x) for x in re.findall(r'\d+', r[11])])
    elif r[0] == 'FAIL':
        fails.append(r[1:5])
nat, aut = {}, {}
for r in rows('out/native_*.tsv'):
    if r[0] == 'M':
        nat[(r[1], int(r[2]), int(r[3]))] = dict(order=int(r[4]), classes=int(r[5]), distinct=int(r[6]), m1=int(r[7]),
                                                 ords=sorted(int(x) for x in re.findall(r'\d+', r[9])))
    elif r[0] == 'A':
        aut[(r[1], int(r[2]), int(r[3]))] = int(r[4])
    elif r[0] == 'FAIL':
        fails.append(['native'] + r[1:5])

print(f'ClassicalMaximals rows: {len(cm)}   native rows: {len(nat)}   |Out| rows: {len(aut)}   failures: {len(fails)}')
for f in fails:
    print('  FAIL', [x[:150] for x in f])

bad = {k: [] for k in ['order', 'm1', 'C', 'T', 'nat_order', 'nat_m1', 'nat_ords', 'out']}
undecided_C, big, tight = [], 0, []
suspect = []
for (t, n, q), d in sorted(cm.items()):
    p, f = prime_power(q)
    if t == 'U' and any(r > 2 for r in factor(f)):
        # ClassicalMaximals 1.1 returns wrong subfield (class C5) subgroups for unitary groups when q = q0^r
        # with r an odd prime (see RESULTS.md), so these rows are not used.
        suspect.append((t, n, q))
        continue
    S = order_classical(t, n, q)
    if d['order'] != S:
        bad['order'].append((t, n, q, d['order'], S))
    if d['m1'] != m1_classical(t, n, q):
        bad['m1'].append((t, n, q, d['m1'], m1_classical(t, n, q)))
    limit = C_CLASSICAL[t][n] + omega(f)
    # number of isomorphism types lies between the number of distinct orders and the number of classes
    if d['distinct'] > limit:
        bad['C'].append((t, n, q, d['distinct'], limit))
    elif d['classes'] > limit:
        undecided_C.append((t, n, q, d['distinct'], d['classes'], limit))
    if S > 10 ** 7:
        big += 1
        T = d['JB'] * max(2, tau(factor(out_classical(t, n, q, p, f))))
        if T >= 1:
            bad['T'].append((t, n, q, float(T)))
        elif T > Fraction(1, 4):
            tight.append((t, n, q, round(float(T), 3)))
for k, d in sorted(nat.items()):
    t, n, q = k
    p, f = prime_power(q)
    if d['order'] != order_classical(t, n, q):
        bad['nat_order'].append((k, d['order']))
    if d['m1'] != m1_classical(t, n, q):
        bad['nat_m1'].append((k, d['m1'], m1_classical(t, n, q)))
    if k in cm and k not in suspect and sorted(set(d['ords'])) != sorted(cm[k]['ords']):
        bad['nat_ords'].append((k, sorted(set(d['ords'])), sorted(cm[k]['ords'])))
    if k in aut and aut[k] != out_classical(t, n, q, p, f):
        bad['out'].append((k, aut[k], out_classical(t, n, q, p, f)))

print(f'unitary rows set aside (subfield-class bug): {len(suspect)}')
print(f'\ngroups of order > 10^7 with a ClassicalMaximals bound: {big}')
labels = {'order': 'order formula vs ClassicalMaximals', 'm1': 'smallest index (KL 5.2.A) vs ClassicalMaximals',
          'C': 'GM Table 3: distinct maximal orders exceed C + pi(f)', 'T': 'T(S) >= 1 with the sigma bound',
          'nat_order': 'order formula vs GAP', 'nat_m1': 'smallest index vs GAP',
          'nat_ords': 'maximal orders: GAP vs ClassicalMaximals', 'out': '|Out| (KL 5.1.A) vs GAP'}
for k, v in bad.items():
    print(f'{labels[k]}: {len(v)} mismatches')
    for x in v[:40]:
        print('   ', x)
print(f'GM Table 3 not decided by counting (distinct orders <= C + pi(f) < classes): {len(undecided_C)}')
for x in undecided_C[:60]:
    print('   ', x)
print('largest T among passing groups:', sorted(tight, key=lambda x: -x[3])[:15])
