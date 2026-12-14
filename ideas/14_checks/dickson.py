# Ind(L2(q)) from Dickson's list of subgroups of PSL(2,q) (Huppert, Endliche Gruppen I, II.8.27),
# J(L2(q)) exactly, compared with the GAP values in compute/simple/table.csv for all q with |L2(q)| <= 10^7.
# No subgroup search: every subgroup order comes from the formulas of the list.
from fractions import Fraction as F
from math import gcd
import csv, os, sys

def factor_pp(q):
    for p in range(2, q + 1):
        if q % p == 0:
            f, r = 0, q
            while r % p == 0: r //= p; f += 1
            return (p, f) if r == 1 else None
def divisors(n): return [k for k in range(1, n + 1) if n % k == 0]

def orders(q):
    p, f = factor_pp(q); d = gcd(2, q - 1); S = q * (q * q - 1) // d
    O = set()
    for m in range(f + 1):                       # (a), (g): E_{p^m} x| C_t, t | gcd(p^m - 1, (q-1)/d)
        for t in divisors(gcd(p**m - 1, (q - 1) // d) if m else 1):
            O.add(p**m * t)
    for z in divisors((q + 1) // d) + divisors((q - 1) // d):   # (b), (c): cyclic z, dihedral 2z
        O.add(z); O.add(2 * z)
    if p > 2 or f % 2 == 0: O.add(12)            # (d) A4
    if (q * q) % 16 == 1: O.add(24)              # (e) S4
    if p == 5 or (q * q) % 5 == 1: O.add(60)     # (f) A5
    for m in divisors(f):                        # (h) PSL(2,p^m), m | f;  PGL(2,p^m), 2m | f
        r = p**m; O.add(r * (r * r - 1) // gcd(2, r - 1))
        if f % (2 * m) == 0: O.add(r * (r * r - 1))
    O = {o for o in O if S % o == 0}
    assert S in O
    return S, O

def J(q):
    S, O = orders(q); return sum(F(o, S) for o in O)

if __name__ == "__main__":
    tab = os.path.join(os.path.dirname(__file__), "../../compute/simple/table.csv")
    gap = {}
    for x in csv.DictReader(open(tab)): gap[x['S']] = (int(x['order_S']), F(x['J']))
    name = lambda q: {4: 'A5', 5: 'A5', 7: 'PSL(3,2)', 9: 'A6'}.get(q, 'PSL(2,%d)' % q)
    qs = [q for q in range(4, 300) if factor_pp(q) and q * (q * q - 1) // gcd(2, q - 1) <= 10**7]
    bad = 0
    for q in qs:
        S, O = orders(q); j = J(q); g = gap[name(q)]
        ok = (g[0] == S and g[1] == j)
        bad += not ok
        if not ok: print("MISMATCH q=%d: Dickson %s, GAP %s" % (q, j, g[1]))
    print("%d values of q, %d mismatches" % (len(qs), bad))
