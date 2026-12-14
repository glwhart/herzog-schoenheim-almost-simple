"""Recompute, in exact arithmetic, every number the paper uses with Theorem 4.1 (the averaged criterion).

No search program computes these; in the paper they are worked by hand in Section 4 (Lambda(C24) and
Lambda(C2 x C2)), Lemma 4.2 (the six almost simple groups with test value >= 1) and the proof of
Theorem 6.2 (the four cases A5 with p = 2, 3, and L2(7), A6 with p = 2). The sets Ind(A5), Ind(L2(7)) and
Ind(A6) are read from the second program's output (compute/check2/simple/check2_task1.csv) and compared
with the sets printed in Lemma 4.2. Every value is checked against the paper with assert.

Definitions, from the statement of Theorem 4.1:
  Lambda(Q) = max over x in Ind(Q) of  sum over h in Ind(Q), h >= x, of gcd(x, h)/h
  P_x = {h*l : h in Ind(Q), h >= x, l in Ind(N), l > 1},  w_x(d) = max of gcd(x, h)/(h*l) over d = h*l
  condition (2): for every x in Ind(Q), sum over d in P_x of w_x(d) < 1
Run: python3 compute/theorem41/values.py   (standard library only)
"""
import csv, os
from fractions import Fraction as F
from math import gcd

here = os.path.dirname(os.path.abspath(__file__))
rows = {r['S']: r for r in csv.DictReader(open(os.path.join(here, '..', 'check2', 'simple', 'check2_task1.csv')))}
Ind = {name: sorted(int(m) for m in rows[key]['Ind_S'].split(',')) for name, key in
       [('A5', 'A5'), ('L2(7)', 'L3(2)'), ('A6', 'A6')]}   # L3(2) is L2(7)
printed = {'A5': [1, 5, 6, 10, 12, 15, 20, 30, 60],
           'L2(7)': [1, 7, 8, 14, 21, 24, 28, 42, 56, 84, 168],
           'A6': [1, 6, 10, 15, 20, 30, 36, 40, 45, 60, 72, 90, 120, 180, 360]}
assert Ind == printed, 'Ind sets differ from Lemma 4.2'

def J(I): return sum(F(1, m) for m in I)
def divisors(n): return [d for d in range(1, n + 1) if n % d == 0]
def lam_sums(IQ): return {x: sum(F(gcd(x, h), h) for h in IQ if h >= x) for x in IQ}
def Lam(IQ): return max(lam_sums(IQ).values())
def cond2(IQ, IN):
    out = {}
    for x in IQ:
        w = {}
        for h in IQ:
            if h < x: continue
            for l in IN:
                if l > 1: d = h * l; w[d] = max(w.get(d, 0), F(gcd(x, h), h * l))
        out[x] = sum(w.values())
    return out
def E_sum(IS, p):
    """sum of 1/e over E = {p^i l : i >= 0, l in Ind(S), l > 1}, as geometric series."""
    least = {}
    for l in IS:
        if l == 1: continue
        j, m = 0, l
        while m % p == 0: m //= p; j += 1
        least[m] = min(least.get(m, j), j)
    return sum(F(1, m * p**j) * F(p, p - 1) for m, j in least.items())

Jm1 = {S: J(I) - 1 for S, I in Ind.items()}
assert Jm1 == {'A5': F(43, 60), 'L2(7)': F(11, 21), 'A6': F(11, 20)}
C2, C2xC2 = [1, 2], [1, 2, 4]

out = []
def check(label, got, paper):
    assert got == paper, (label, got, paper)
    out.append(f'{label:62s} {str(got):>10s}   (paper: {paper})')

# Section 4
check('Lambda(C24)', Lam(divisors(24)), F(8, 3))
check('J(C24)', J(divisors(24)), F(5, 2))
check('Lambda(C2) = J(C2)', Lam(C2), F(3, 2))
s = lam_sums(C2xC2)
check('Lambda(C2 x C2): sum for x = 1', s[1], F(7, 4))
check('Lambda(C2 x C2): sum for x = 2', s[2], F(3, 2))
check('Lambda(C2 x C2): sum for x = 4', s[4], F(1))
# Lemma 4.2
check('S6, PGL(2,9), M10: Lambda(C2) (J(A6) - 1)', Lam(C2) * Jm1['A6'], F(33, 40))
check('PGL(2,7): Lambda(C2) (J(L2(7)) - 1)', Lam(C2) * Jm1['L2(7)'], F(11, 14))
check('Aut(A6): Lambda(C2 x C2) (J(A6) - 1)', Lam(C2xC2) * Jm1['A6'], F(77, 80))
check('S5: Lambda(C2) (J(A5) - 1), not below 1', Lam(C2) * Jm1['A5'], F(43, 40))
P1 = sorted({h * l for h in C2 for l in Ind['A5'] if l > 1})
assert P1 == [5, 6, 10, 12, 15, 20, 24, 30, 40, 60, 120], P1
c = cond2(C2, Ind['A5'])
check('S5: condition (2), x = 1', c[1], F(95, 120))
check('S5: condition (2), x = 2', c[2], F(43, 60))
# Theorem 6.2: which S and p need the sharper criterion (J(S) - 1 > (p - 1)/p), and the sums over E
need = sorted((S, p) for S in Jm1 for p in (2, 3, 5, 7) if Jm1[S] > F(p - 1, p))
assert need == [('A5', 2), ('A5', 3), ('A6', 2), ('L2(7)', 2)], need
check('Theorem 6.2: A5, p = 2, sum over E', E_sum(Ind['A5'], 2), F(13, 15))
check('Theorem 6.2: A5, p = 3, sum over E', E_sum(Ind['A5'], 3), F(9, 10))
check('Theorem 6.2: L2(7), p = 2, sum over E', E_sum(Ind['L2(7)'], 2), F(5, 7))
check('Theorem 6.2: A6, p = 2, sum over E', E_sum(Ind['A6'], 2), F(23, 30))
print('\n'.join(out))
print('All', len(out), 'values agree with the paper.')
