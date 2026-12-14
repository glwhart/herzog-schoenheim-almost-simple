"""Simple groups of Lie type: order, |Out|, smallest index m1, and Garonzi-Margolis' bound on
the number ell of isomorphism types of maximal subgroups.

Conventions follow Garonzi-Margolis (GM, arXiv 2509.25118v2) Section 4: classical groups are
given by the dimension n of the natural module and q (for PSU the field is F_{q^2}).
Only one name per group (smaller n preferred, PSL preferred), as in GM.

Sources:
  orders, |Out|: Kleidman-Liebeck (KL) Table 5.1.A; Atlas.
  m1: KL Table 5.2.A (Cooperstein; Patton; Vasil'ev for exceptional; collected in GM Table 5
      and their ref. [18, Table 4]).
  ell: GM Table 3 (classical, n <= 12): ell <= C + pi(k), q = p^k;
       GM Table 5 (exceptional): ell <= C + log2 log2 q.
"""
from math import gcd, log2, floor, prod
from common import factor, omega

C_CLASSICAL = {
    'L':  {2: 5, 3: 9, 4: 14, 5: 12, 6: 23, 7: 14, 8: 20, 9: 21, 10: 29, 11: 21, 12: 31},
    'U':  {3: 8, 4: 13, 5: 10, 6: 20, 7: 11, 8: 17, 9: 16, 10: 25, 11: 16, 12: 26},
    'S':  {4: 9, 6: 17, 8: 18, 10: 16, 12: 24},
    'O':  {7: 12, 9: 21, 11: 19},
    'O+': {8: 22, 10: 20, 12: 31},
    'O-': {8: 10, 10: 19, 12: 21},
}


def order_classical(t, n, q):
    if t == 'L':
        return q ** (n * (n - 1) // 2) * prod(q ** i - 1 for i in range(2, n + 1)) // gcd(n, q - 1)
    if t == 'U':
        return q ** (n * (n - 1) // 2) * prod(q ** i - (-1) ** i for i in range(2, n + 1)) // gcd(n, q + 1)
    if t == 'S':
        m = n // 2
        return q ** (m * m) * prod(q ** (2 * i) - 1 for i in range(1, m + 1)) // gcd(2, q - 1)
    if t == 'O':
        m = (n - 1) // 2
        return q ** (m * m) * prod(q ** (2 * i) - 1 for i in range(1, m + 1)) // 2
    if t == 'O+':
        m = n // 2
        return q ** (m * (m - 1)) * (q ** m - 1) * prod(q ** (2 * i) - 1 for i in range(1, m)) // gcd(4, q ** m - 1)
    if t == 'O-':
        m = n // 2
        return q ** (m * (m - 1)) * (q ** m + 1) * prod(q ** (2 * i) - 1 for i in range(1, m)) // gcd(4, q ** m + 1)
    raise ValueError(t)


def out_classical(t, n, q, p, f):
    if t == 'L':
        return gcd(2, q - 1) * f if n == 2 else 2 * gcd(n, q - 1) * f
    if t == 'U':
        return 2 * gcd(n, q + 1) * f
    if t == 'S':
        return gcd(2, q - 1) * f * (2 if (n == 4 and p == 2) else 1)
    if t == 'O':
        return 2 * f
    if t == 'O+':
        m = n // 2
        return (6 if m == 4 else 2) * gcd(4, q ** m - 1) * f
    if t == 'O-':
        m = n // 2
        return 2 * gcd(4, q ** m + 1) * f
    raise ValueError(t)


def m1_classical(t, n, q):
    """Smallest index of a proper subgroup, KL Table 5.2.A (only cases of order > 10^7 matter)."""
    if t == 'L':
        exc = {(2, 5): 5, (2, 7): 7, (2, 9): 6, (2, 11): 11, (4, 2): 8}
        return exc.get((n, q), (q ** n - 1) // (q - 1))
    if t == 'U':
        if n == 3:
            return 50 if q == 5 else q ** 3 + 1
        if n == 4:
            return (q + 1) * (q ** 3 + 1)
        if q == 2 and n % 2 == 0:
            return 2 ** (n - 1) * (2 ** n - 1) // 3
        return (q ** n - (-1) ** n) * (q ** (n - 1) - (-1) ** (n - 1)) // (q * q - 1)
    if t == 'S':
        m = n // 2
        if q == 2:
            return 2 ** (m - 1) * (2 ** m - 1)
        if (m, q) == (2, 3):
            return 27
        return (q ** n - 1) // (q - 1)
    if t == 'O':
        m = (n - 1) // 2
        if q == 3:
            return 3 ** m * (3 ** m - 1) // 2
        return (q ** (2 * m) - 1) // (q - 1)
    if t == 'O+':
        m = n // 2
        if q == 2:
            return 2 ** (m - 1) * (2 ** m - 1)
        if q == 3:
            return 3 ** (m - 1) * (3 ** m - 1) // 2
        return (q ** m - 1) * (q ** (m - 1) + 1) // (q - 1)
    if t == 'O-':
        m = n // 2
        return (q ** m + 1) * (q ** (m - 1) - 1) // (q - 1)
    raise ValueError(t)


def m1_gm_lower(t, n, q):
    """GM Table 2 lower bounds for m1 (sanity check on m1_classical)."""
    if t == 'L':
        return q ** (n - 1)
    if t == 'U':
        if n == 3:
            return q ** 4 / (q + 1) if q != 5 else 50
        if n == 4:
            return (q + 1) * (q ** 3 + 1)
        return q ** (2 * n - 2) / (q + 1)
    if t == 'S':
        return 2 ** (n - 2) if q == 2 else q ** (n - 1)
    return q ** (n - 2)


def valid_classical(t, n, q):
    """GM's choice of one name per group (and simplicity)."""
    if t == 'L':
        return n >= 2 and (n, q) not in [(2, 2), (2, 3), (2, 4), (2, 5), (2, 9), (3, 2), (4, 2)]
    if t == 'U':
        return n >= 3 and (n, q) not in [(3, 2), (4, 2)]   # U4(2) = S4(3); U4(q) = O-6(q) kept as U
    if t == 'S':
        return n >= 4 and n % 2 == 0 and (n, q) != (4, 2)
    if t == 'O':
        return n >= 7 and n % 2 == 1 and q % 2 == 1
    if t in ('O+', 'O-'):
        return n >= 8 and n % 2 == 0
    return False


# ---------------- exceptional ----------------
def exceptional(t, q, p, f):
    """Return (order, |Out|, m1, C) using GM Table 5. Valid q ranges are checked by caller."""
    q2 = q * q
    if t == 'Sz':
        return q2 * (q2 + 1) * (q - 1), f, q2 + 1, 4
    if t == 'G2':
        m1 = {3: 351, 4: 416}.get(q, (q ** 6 - 1) // (q - 1))
        return q ** 6 * (q ** 6 - 1) * (q2 - 1), f * (2 if p == 3 else 1), m1, 11
    if t == 'Ree':
        return q ** 3 * (q ** 3 + 1) * (q - 1), f, q ** 3 + 1, 5
    if t == '3D4':
        return q ** 12 * (q ** 8 + q ** 4 + 1) * (q ** 6 - 1) * (q2 - 1), 3 * f, (q + 1) * (q ** 8 + q ** 4 + 1), 12
    if t == 'F4':
        return q ** 24 * prod(q ** i - 1 for i in (2, 6, 8, 12)), f * (2 if p == 2 else 1), (q ** 4 + 1) * (q ** 12 - 1) // (q - 1), 19
    if t == '2F4':
        return q ** 12 * (q ** 6 + 1) * (q ** 4 - 1) * (q ** 3 + 1) * (q - 1), f, (q ** 6 + 1) * (q + 1) * (q ** 3 + 1), 9
    if t == 'E6':
        d = gcd(3, q - 1)
        return q ** 36 * prod(q ** i - 1 for i in (2, 5, 6, 8, 9, 12)) // d, 2 * d * f, (q ** 9 - 1) * (q ** 8 + q ** 4 + 1) // (q - 1), 27
    if t == '2E6':
        d = gcd(3, q + 1)
        return q ** 36 * prod(q ** i - (-1) ** i for i in (2, 5, 6, 8, 9, 12)) // d, 2 * d * f, (q ** 12 - 1) * (q ** 6 - q ** 3 + 1) * (q ** 4 + 1) // (q - 1), 25
    if t == 'E7':
        d = gcd(2, q - 1)
        return q ** 63 * prod(q ** i - 1 for i in (2, 6, 8, 10, 12, 14, 18)) // d, d * f, (q ** 14 - 1) * (q ** 9 + 1) * (q ** 5 + 1) // (q - 1), 50
    if t == 'E8':
        return q ** 120 * prod(q ** i - 1 for i in (2, 8, 12, 14, 18, 20, 24, 30)), f, (q ** 30 - 1) * (q ** 12 + 1) * (q ** 10 + 1) * (q ** 6 + 1) // (q - 1), 166
    raise ValueError(t)


def exc_valid(t, q, p, f):
    if t == 'Sz':
        return p == 2 and f % 2 == 1 and f >= 3
    if t == 'Ree':
        return p == 3 and f % 2 == 1 and f >= 3
    if t == '2F4':
        return p == 2 and f % 2 == 1 and f >= 3      # 2F4(2)' handled with sporadics
    if t == 'G2':
        return q >= 3                                  # G2(2)' = U3(3)
    return True


def tau_int(n):
    from common import tau
    return tau(factor(n))
