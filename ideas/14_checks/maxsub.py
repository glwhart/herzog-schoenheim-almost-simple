# Bounds on J(L2(q)) - 1 from the MAXIMAL subgroups of L2(q) only (Dickson 1901, as stated by
# Giudici, arXiv:math/0703685, Theorems 2.1 and 2.2, read in the arXiv text on 2 Dec 2026).
# Every proper subgroup H lies in a maximal M, so |H| divides |M|.  Hence
#   J(S) - 1 = sum over distinct proper subgroup orders o of o/|S|
#           <= U(q) = sum over o in (union of divisor sets of |M|), o < |S|, of o/|S|
#           <= A(q) = sum over the types M of sigma(|M|)/|S|   (paper 1, eq-maxsum with J(M) <= sigma(|M|)/|M|)
# Including a subgroup that is not maximal only makes the bound larger, so the list below
# ignores the small-q exceptions in Giudici's conditions ("q >= 13", "q != 7, 9").
from fractions import Fraction as F
from math import gcd, log, sqrt, log2
import csv, os
from dickson import factor_pp, divisors

def primes_of(n): return [r for r in range(2, n + 1) if n % r == 0 and all(r % s for s in range(2, r))]

def maximal_orders(q):
    p, f = factor_pp(q); d = gcd(2, q - 1); S = q * (q * q - 1) // d
    M = [q * (q - 1) // d, 2 * (q - 1) // d, 2 * (q + 1) // d]      # Borel, two dihedral
    if p == 2:
        for r in primes_of(f):
            q0 = round(q ** (1 / r)); M.append(q0 * (q0 * q0 - 1))   # PGL(2,q0) = L2(q0)
    else:
        if f == 1 and q % 8 in (3, 5) and q % 10 not in (1, 9): M.append(12)
        if f == 1 and q % 8 in (1, 7): M.append(24)
        if q % 10 in (1, 9) and (f == 1 or (f == 2 and p % 10 in (3, 7))): M.append(60)
        if f % 2 == 0:
            q0 = round(sqrt(q)); M.append(q0 * (q0 * q0 - 1))          # PGL(2,q0)
        for r in primes_of(f):
            if r > 2:
                q0 = round(q ** (1 / r)); M.append(q0 * (q0 * q0 - 1) // 2)  # PSL(2,q0)
    return S, [m for m in M if S % m == 0 and m < S]

def U(q):
    S, M = maximal_orders(q)
    O = set()
    for m in M: O.update(divisors(m))
    return sum(F(o, S) for o in O if o < S)

def A(q):
    """Hand bound: Borel + dihedral + A4,S4,A5 + subfield."""
    p, f = factor_pp(q)
    a = 2 * (1 + log(q)) / (q + 1) + 6 * (1 + log(q + 1)) / (q * q - 1) + 512 / (q * (q * q - 1))
    if f > 1: a += 2 * (1 + 1.5 * log(q)) * (sqrt(q) + log2(log2(q))) / (q * q - 1)
    return a
def A_noF(q):   # the same with the subfield term always on (needed for a bound monotone in q)
    return 2*(1+log(q))/(q+1) + 6*(1+log(q+1))/(q*q-1) + 512/(q*(q*q-1)) + 2*(1+1.5*log(q))*(sqrt(q)+log2(log2(q)))/(q*q-1)

def tau(n): return sum(1 for k in range(1, n + 1) if n % k == 0)
