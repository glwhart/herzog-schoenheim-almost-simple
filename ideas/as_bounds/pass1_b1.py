"""Pass 1: Garonzi-Margolis' own bound B1 (Cor. 2.5) against 1/tau(|Out S|), for every simple
group of Lie type with |S| > 10^7 and n <= 12 (classical) or exceptional, q up to QMAX.
Prints the groups where B1 * tau(|Out|) >= 1 (not settled by this crude bound)."""
from math import log, log2, floor
from common import B_gm, prime_powers_upto, factor, tau
from families import *

QMAX = 2 ** 20
PP = prime_powers_upto(QMAX)
fails = []
for t, Cs in C_CLASSICAL.items():
    for n, C in Cs.items():
        for q, p, f in PP:
            if not valid_classical(t, n, q) or (t in ('O',) and p == 2):
                continue
            S = order_classical(t, n, q)
            if S <= 10 ** 7:
                continue
            m1 = m1_classical(t, n, q)
            assert m1 >= m1_gm_lower(t, n, q) - 1e-9, (t, n, q)
            ell = C + omega(f)
            b1 = ell / m1 * B_gm(-(-S // m1))
            T = tau(factor(out_classical(t, n, q, p, f)))
            if b1 * T >= 1:
                fails.append((t, n, q, S, b1, T))
            elif q > 4096 and n > 2:
                break
for t in ['Sz', 'G2', 'Ree', '3D4', 'F4', '2F4', 'E6', '2E6', 'E7', 'E8']:
    for q, p, f in PP:
        if not exc_valid(t, q, p, f):
            continue
        S, out, m1, C = exceptional(t, q, p, f)
        if S <= 10 ** 7:
            continue
        ell = C + floor(log2(log2(q)))
        b1 = ell / m1 * B_gm(-(-S // m1))
        T = tau(factor(out))
        if b1 * T >= 1:
            fails.append((t, 0, q, S, b1, T))
        elif q > 4096:
            break
from collections import Counter
print(len(fails))
c = Counter((x[0], x[1]) for x in fails)
for k in sorted(c):
    qs = [x[2] for x in fails if (x[0], x[1]) == k]
    print(k, c[k], 'max q', max(qs), qs[:40])
