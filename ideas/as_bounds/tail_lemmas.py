"""Numbers for paper1/TAIL_LEMMAS.md (Lemmas T1 and T2).

T1: classical groups of dimension n <= 12 and exceptional groups. Majorant
      F(q) = E * tau*(D) * 2 sqrt(u) * (C + log2 u) * ln(r u ln 2) * 2^(-a u),   u = log2 q,
    which is decreasing for q >= 8. Prints F at the cutoff used by pass1_b1.py and the first
    prime power q0 >= 8 with F(q0) < 1.
T2: classical groups of dimension n >= 13. Majorant
      M(n,u) = 52 G1 + 63 G2,
      G1 = (n u)^1.5 (2 ln n + ln u) 2^(-u(n-2)),
      G2 = n^5.7 u^1.5 (ln 3n + ln u) 2^(-u n(n-8)/2),
    decreasing in n and in u. Prints M at the corners that matter, and the sharper bound of
    pass2_large_n.py for the groups with q = 2 that M does not settle.
Standard library only."""
from math import log, log2, sqrt, exp, floor
from common import B, factor, factor_product, tau, prime_powers_upto
from families import C_CLASSICAL, order_classical, out_classical, m1_classical

E = 2.7811          # e^gamma + 1 = 2.78107..., rounded up


def taustar(D):
    return max(sum(1 for d in range(1, x + 1) if x % d == 0) for x in range(1, D + 1))


def F(q, C, r, a, D):
    u = log2(q)
    return E * taustar(D) * 2 * sqrt(u) * (C + log2(u)) * log(r * u * log(2)) * 2 ** (-a * u)


# (name, C, r, a, D): l <= C + log2 log2 q, |S| <= q^r, m1 >= q^a, |Out| = d f with d <= D
rows = []
for t, Cs in C_CLASSICAL.items():
    for n, C in Cs.items():
        if t == 'L':
            a, D = n - 1, (2 * n if n > 2 else 2)
        elif t == 'U':
            a, D = {3: 2, 4: 4}.get(n, 2 * n - 4), 2 * n
        elif t == 'S':
            a, D = n - 1, 2
        elif t == 'O':
            a, D = n - 2, 2
        elif t == 'O+':
            a, D = n - 2, (24 if n == 8 else 8)
        else:
            a, D = n - 2, 8
        rows.append((f'{t}{n}', C, n * n, a, D, 2 ** 20 if (t, n) == ('L', 2) else 4096))
for name, C, r, a, D in [('Sz', 4, 6, 2, 1), ('G2', 11, 14, 5, 2), ('2G2', 5, 8, 3, 1), ('3D4', 12, 29, 9, 3),
                         ('F4', 19, 52, 15, 2), ('2F4', 9, 28, 10, 1), ('E6', 27, 78, 16, 6),
                         ('2E6', 25, 82, 20, 6), ('E7', 50, 133, 27, 2), ('E8', 166, 248, 57, 1)]:
    rows.append((name, C, r, a, D, 4096))

PP = [q for q, p, f in prime_powers_upto(2 ** 20) if q >= 8]
print('T1: family, C, r, a, D, tau*(D), F(cutoff), first prime power q0 >= 8 with F(q0) < 1')
worst = 0
for name, C, r, a, D, cut in rows:
    Fc = F(cut, C, r, a, D)
    q0 = next(q for q in PP if F(q, C, r, a, D) < 1)
    if cut == 4096:
        worst = max(worst, Fc)
    print(f'| {name} | {C} | {r} | {a} | {D} | {taustar(D)} | {Fc:.1e} (q = {cut}) | {q0} |')
print('largest F(4096):', worst)


def G1(n, u):
    return (n * u) ** 1.5 * (2 * log(n) + log(u)) * 2 ** (-u * (n - 2))


def G2(n, u):
    return n ** 5.7 * u ** 1.5 * (log(3 * n) + log(u)) * 2 ** (-u * n * (n - 8) / 2)


def M(n, u):
    return 52 * G1(n, u) + 63 * G2(n, u)


print('\nT2: M(n, log2 q)')
for n, q in [(13, 3), (13, 4), (17, 2), (16, 2), (15, 2), (14, 2), (13, 2)]:
    print(f'  M({n}, q={q}) = {M(n, log2(q)):.4f}   (52 G1 = {52 * G1(n, log2(q)):.4f}, 63 G2 = {63 * G2(n, log2(q)):.2e})')


def order_factors(t, n, q):
    if t == 'L':
        return [q] * (n * (n - 1) // 2) + [q ** i - 1 for i in range(2, n + 1)]
    if t == 'U':
        return [q] * (n * (n - 1) // 2) + [q ** i - (-1) ** i for i in range(2, n + 1)]
    m = n // 2
    if t == 'S':
        return [q] * (m * m) + [q ** (2 * i) - 1 for i in range(1, m + 1)]
    e = -1 if t == 'O+' else 1
    return [q] * (m * (m - 1)) + [q ** m + e] + [q ** (2 * i) - 1 for i in range(1, m)]


def rankin(X, f):
    """Upper bound for the sum of the divisors d < X of the integer with factorisation f:
    d = d^s d^(1-s) <= d^s X^(1-s), so the sum is at most X^(1-s) sigma_s."""
    best = None
    for s in [i / 40 for i in range(41)]:
        lv = (1 - s) * log(X) + sum(log(sum(float(p) ** (s * j) for j in range(e + 1))) for p, e in f.items())
        best = lv if best is None else min(best, lv)
    return best          # natural log of the bound


print('\nT2: the groups with q = 2, 13 <= n <= 16 (sharper bound, as in pass2_large_n.py)')
print('| S | k | m1 | k B(|S|/m1)/m1 | B(X) D(X)/|S| <= | tau(|Out|) | product |')
for n in range(13, 17):
    for t in ['L', 'U', 'S', 'O+', 'O-']:
        if t in ('S', 'O+', 'O-') and n % 2:
            continue
        q = 2
        S = order_classical(t, n, q)
        m1 = m1_classical(t, n, q)   # for U, n even: Guest-Morris-Praeger-Spiga 2015, Table 4 (KL 5.2.A is wrong here)
        X = q ** (3 * (2 if t == 'U' else 1) * n)
        k = floor(1.5 * n + 14 * sqrt(n) + 12)          # log2 log2 2 = 0
        t1 = k * B(-(-S // m1)) / m1 * 1.000001
        fac = factor_product(order_factors(t, n, q))
        assert all(v > 0 for v in fac.values())
        t2 = exp(log(B(X)) + rankin(X, fac) - log(S)) * 1.000001
        T = max(2, tau(factor(out_classical(t, n, q, 2, 1))))
        print(f'| {t}{n}(2) | {k} | {m1} | {t1:.4f} | {t2:.1e} | {T} | {(t1 + t2) * T:.3f} |')
