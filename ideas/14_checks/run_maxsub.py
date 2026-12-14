from maxsub import *
from dickson import J
qs = [q for q in range(4, 2000) if factor_pp(q)]
# 1. sanity: U and A are >= the exact J - 1 (exact for q <= 271 from Dickson's full list, = GAP)
bad = [q for q in qs if q <= 271 and not (U(q) >= J(q) - 1 and A(q) >= float(J(q) - 1) - 1e-12)]
print("U, A below exact J-1 at:", bad)
# 2. uniform tail: 2 sqrt(2 log2 q) * A_noF(q) < 1
tail = lambda q: 2 * sqrt(2 * log2(q)) * A_noF(q)
q1 = next(q for q in range(4, 10**5) if all(tail(r) < 1 for r in range(q, 10**5)))
print("uniform tail from q =", q1, "value", round(tail(q1), 3), "| at 1000, 10^4:", round(tail(1000), 3), round(tail(10**4), 3))
# Proposition 7.9 starts the one-inequality range at q = 128 (since 12 Dec 2026), for a wider margin than q1 gives
Q0 = 128
mid = [(round(tau(gcd(2, q - 1) * factor_pp(q)[1]) * A(q), 3), q) for q in qs if 23 <= q < Q0 and q not in (25, 27)]
print("paper: tail at q =", Q0, "value", round(tail(Q0), 3), "| middle range 23 <= q <", Q0, ":", len(mid), "prime powers, largest tau*A", max(mid))
# 3. q < q1: actual tau(df) with A, then U
rows = []
for q in qs:
    if q >= q1: break
    p, f = factor_pp(q); t = tau(gcd(2, q - 1) * f)
    if t * A(q) < 1: continue
    u = U(q); ex = J(q) - 1 if q <= 271 else None
    rows.append((q, t, round(t * A(q), 3), u, round(float(t * u), 3), ex, round(float(ex), 4) if ex is not None else None))
print("q, tau(df), tau*A, U, tau*U, exact J-1")
for r in rows: print(*r)
