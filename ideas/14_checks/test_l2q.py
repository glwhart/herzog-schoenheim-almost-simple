# (1) The test of Theorem 1 for every almost simple G with socle L2(q), q <= 271, using J from Dickson.
#     Out(L2(q)) = C_d x C_f is abelian, so |Ind(G/S)| = tau(|G/S|) <= tau(d f).
# (2) A bound B(q) on J(L2(q)) - 1 provable by hand from Dickson's list, and the q from which
#     tau_max(q) * B(q) < 1, where tau_max(q) = 4 sqrt(log2 q) >= tau(d f).
from math import gcd, log, sqrt, log2
from fractions import Fraction as F
from dickson import orders, J, factor_pp
def tau(n): return sum(1 for k in range(1, n + 1) if n % k == 0)
qs = [q for q in range(4, 272) if factor_pp(q)]
fail = []
for q in qs:
    p, f = factor_pp(q); d = gcd(2, q - 1)
    t = tau(d * f) * (J(q) - 1)
    if t >= 1: fail.append((q, d * f, float(t)))
print("q <= 271 where tau(d f)(J - 1) >= 1:", fail)
def B(q):
    return 2*(1+log(q))/(q+1) + 6*(1+log(q))/(q*q-1) + 192/(q*(q*q-1)) + 4.6*sqrt(q)/(q*q-1)
def T(q): return 4*sqrt(log2(q))*B(q)
q0 = next(q for q in range(4, 10**6) if all(T(r) < 1 for r in range(q, q + 5000)))
print("uniform bound below 1 from q =", q0, " T(q0) =", round(T(q0), 3))
print("T at 200, 300, 1000, 10^4:", [round(T(q), 3) for q in (200, 300, 1000, 10**4)])
# J - 1 <= B(q) must hold where we can check it exactly
print("B(q) >= J(q) - 1 for all q <= 271:", all(B(q) >= float(J(q) - 1) for q in qs))
