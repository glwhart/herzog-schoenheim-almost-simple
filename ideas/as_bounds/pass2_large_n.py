"""Pass 2: classical groups of dimension n >= 13 (not covered by GM Table 3).

Bound (GM Lemma 4.3, with Robin's B in place of (e^g+1) lnln, and the small-order sum done
with the divisors of |G|):
  J(G) - 1 <= k * B(|G|/m1) / m1  +  B(X) * D(X) / |G|,
  X = q^(3 delta n) (delta = 2 for unitary, else 1),
  k  = floor((3/2) n + 14 sqrt(n) + 12 + log2 log2 q)   (iso types of maximal subgroups of order >= X;
       GM Lemma 4.3 via Liebeck's theorem = GM Lemma 4.1 and Guralnick-Kantor-Saxl = GM Lemma 4.2),
  D(X) = sum of the divisors d of |G| with d < X (an upper bound for the sum of the distinct
       orders of the remaining maximal subgroups), bounded by Rankin's trick
       D(X) <= X^(1-s) sigma_s(|G|) for 0 <= s <= 1 when |G| can be factored, else X^2.
Checks k-term + small-term < 1/tau(|Out|) for 13 <= n <= NMAX and q <= QMAX; prints failures.
The tail n > NMAX or q > QMAX is handled in the write-up with GM's inequality (12).
"""
from math import log, log2, sqrt, floor, gcd
from common import B, prime_powers_upto, factor, factor_product, tau
from families import order_classical, out_classical, m1_classical

NMAX, QMAX = 64, 1024


def order_factors(t, n, q):
    """List of integer factors whose product is |G| times the gcd denominator (for factoring)."""
    if t == 'L':
        return [q] * (n * (n - 1) // 2) + [q ** i - 1 for i in range(2, n + 1)]
    if t == 'U':
        return [q] * (n * (n - 1) // 2) + [q ** i - (-1) ** i for i in range(2, n + 1)]
    if t in ('S', 'O'):
        m = n // 2
        return [q] * (m * m) + [q ** (2 * i) - 1 for i in range(1, m + 1)]
    m = n // 2
    e = -1 if t == 'O+' else 1
    return [q] * (m * (m - 1)) + [q ** m + e] + [q ** (2 * i) - 1 for i in range(1, m)]


def rankin(X, f):
    best = float(X) ** 2
    for s in [i / 40 for i in range(41)]:
        lv = (1 - s) * log(X)
        for p, e in f.items():
            # log sigma_s(p^e)
            lv += log(sum(float(p) ** (s * j) for j in range(e + 1)))
        best = min(best, pow(2.718281828459045, lv))
    return best * 1.000001


fails = []
worst = []
for t in ['L', 'U', 'S', 'O', 'O+', 'O-']:
    for n in range(13, NMAX + 1):
        if t in ('S', 'O+', 'O-') and n % 2:
            continue
        if t == 'O' and n % 2 == 0:
            continue
        for q, p, f in prime_powers_upto(QMAX):
            if t == 'O' and p == 2:
                continue
            G = order_classical(t, n, q)
            m1 = m1_classical(t, n, q)
            delta = 2 if t == 'U' else 1
            X = q ** (3 * delta * n)
            k = floor(1.5 * n + 14 * sqrt(n) + 12 + (log2(log2(q)) if q > 2 else 0))
            term1 = pow(2.718281828459045, log(k * B(-(-G // m1))) - log(m1)) * 1.000001
            lg = log(G)
            small2 = 2 * log(X) - lg
            if small2 < -40:
                term2 = B(X) * pow(2.718281828459045, small2)
            else:
                fac = factor_product(order_factors(t, n, q))
                term2 = pow(2.718281828459045, log(B(X) * rankin(X, fac)) - lg) * 1.000001
            T = tau(factor(out_classical(t, n, q, p, f)))
            tot = (term1 + term2) * T
            if tot >= 1:
                fails.append((t, n, q, term1, term2, T, tot))
                print('FAIL', t, n, q, round(term1, 4), term2, T, round(tot, 3), flush=True)
            worst.append((tot, t, n, q, term1, term2, T, small2 >= -40))
worst.sort(reverse=True)
for w in worst[:12]:
    print('worst', [round(w[0], 4)] + list(w[1:4]) + [round(w[4], 5), '%.2e' % w[5], w[6], 'rankin' if w[7] else 'X^2'])
print('failures:', len(fails))
