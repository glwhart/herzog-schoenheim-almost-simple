"""Tail bounds: groups beyond the ranges enumerated in pass1_b1.py (q <= 4096 for rank >= 2 and
exceptional, q <= 2^20 for PSL(2,q)) and pass2_large_n.py (13 <= n <= 64, q <= 1024).

For each family we evaluate a majorant F(q) of  B1(S) * tau(|Out S|)  that is a product of powers
of log q times q^(-a) with a >= 1, hence decreasing for q beyond a small value; we print F at the
start of the tail and at a few larger q. Ingredients:
  B1 <= (C + log2 log2 q) * (e^g+1) ln ln(q^N) / m1_low(q)   (|S| <= q^N, GM Tables 2, 3, 5)
  tau(|Out|) <= tau_max(d*g) * tau(f) <= tau_max(d*g) * 2 sqrt(f),  f <= log2 q.
"""
from math import log, log2, sqrt
E = 2.7811
def taumax(m):
    def t(x): return sum(1 for d in range(1, x + 1) if x % d == 0)
    return max(t(x) for x in range(1, m + 1))
rows = []
# classical n <= 12: (type, n, C, N exponent with |S| <= q^N, m1 lower bound exponent a: m1 >= q^a, max d*g)
from families import C_CLASSICAL
for t, Cs in C_CLASSICAL.items():
    for n, C in Cs.items():
        N = n * n
        if t == 'L': a, dg = n - 1, (2 * n if n > 2 else 2)
        elif t == 'U': a, dg = {3: 3, 4: 4}.get(n, 2 * n - 4), 2 * n   # m1: q^3+1; (q+1)(q^3+1); q^(2n-2)/(q+1)
        elif t == 'S': a, dg = n - 1, 4
        elif t == 'O': a, dg = n - 2, 2
        elif t == 'O+': a, dg = n - 2, 24
        else: a, dg = n - 2, 8
        rows.append((f'{t}{n}', C, N, a, dg, 2 ** 20 if (t == 'L' and n == 2) else 4096))
for name, C, N, a, dg in [('Sz', 4, 5, 2, 1), ('G2', 11, 14, 5, 2), ('Ree', 5, 7, 3, 1), ('3D4', 12, 28, 9, 3),
                          ('F4', 19, 52, 15, 2), ('2F4', 9, 26, 10, 1), ('E6', 27, 78, 16, 6),
                          ('2E6', 25, 78, 20, 6), ('E7', 50, 133, 27, 2), ('E8', 166, 248, 57, 1)]:
    rows.append((name, C, N, a, dg, 4096))
worst = 0
for name, C, N, a, dg, q0 in rows:
    vals = []
    for q in [q0 + 1, 10 * q0, 1e3 * q0, 1e9 * q0, 1e30 * q0]:
        lF = log((C + log2(log2(q))) * E * log(N * log(q)) * taumax(dg) * 2 * sqrt(log2(q))) - a * log(q)
        F = 10 ** (lF / log(10))
        vals.append(F)
    assert all(vals[i] >= vals[i + 1] for i in range(len(vals) - 1)), name
    worst = max(worst, vals[0])
    print(f'{name:5s} tail from q > {q0:8d}: F = ' + ', '.join(f'{v:.2e}' for v in vals))
print('largest F at start of tail:', worst)
