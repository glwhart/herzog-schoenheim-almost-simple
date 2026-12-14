"""Data on the finite simple groups used by scan.py.

Written from standard facts and from Garonzi--Margolis, arXiv:2509.25118v2 (called GM below),
without reference to the first computation in hs/compute/simple, tight, sort or hs/ideas.

For every family we give
  * the order, as a list of integer factors and a divisor (so the order can be factored cheaply),
  * |Out(S)|,
  * m1 = the smallest index of a proper subgroup,
  * the constant C of GM Table 3 (classical, dimension <= 12) or GM Table 5 (exceptional).

Sources of the formulas.
  Orders: the standard order formulas (Wilson, The Finite Simple Groups, ch. 3-4; GM Table 5).
  |Out(S)|: Kleidman--Liebeck Table 5.1.A as usually quoted (diagonal x field x graph).
  m1 (classical): Kleidman--Liebeck Table 5.2.A (Cooperstein), with the correction of Mazurov
     for U_n(2), n even, where the stabilizer of a non-isotropic point has index
     2^(n-1)(2^n-1)/3, smaller than the isotropic-point index (U_6(2): 672, not 693).
  m1 (exceptional): GM Table 5 (from Vasil'ev, via Guest--Morris--Praeger--Spiga Table 4).
"""

from math import gcd, isqrt

# ---------------------------------------------------------------------------------------------
# primes and prime powers


def primes_upto(n):
    sieve = bytearray([1]) * (n + 1)
    sieve[0] = sieve[1] = 0
    for i in range(2, isqrt(n) + 1):
        if sieve[i]:
            sieve[i * i :: i] = bytearray(len(range(i * i, n + 1, i)))
    return [i for i in range(n + 1) if sieve[i]]


def prime_powers_upto(n):
    """Sorted list of (q, p, f) with q = p^f <= n, f >= 1."""
    out = []
    for p in primes_upto(n):
        q, f = p, 1
        while q <= n:
            out.append((q, p, f))
            q *= p
            f += 1
    out.sort()
    return out


# ---------------------------------------------------------------------------------------------
# classical groups.  t in {'L','U','S','O','O+','O-'}; n is the dimension of the natural module
# (GM's "parameter n"); for 'U' the field has q^2 elements.

CLASSICAL_TYPES = ("L", "U", "S", "O", "O+", "O-")

# GM Table 3: C with  ell <= C + pi(k),  q = p^k,  ell = number of isomorphism types of maximal
# subgroups.
GM_TABLE3 = {
    "L": {2: 5, 3: 9, 4: 14, 5: 12, 6: 23, 7: 14, 8: 20, 9: 21, 10: 29, 11: 21, 12: 31},
    "U": {3: 8, 4: 13, 5: 10, 6: 20, 7: 11, 8: 17, 9: 16, 10: 25, 11: 16, 12: 26},
    "S": {4: 9, 6: 17, 8: 18, 10: 16, 12: 24},
    "O": {7: 12, 9: 21, 11: 19},
    "O+": {8: 22, 10: 20, 12: 31},
    "O-": {8: 10, 10: 19, 12: 21},
}

# GM's sharper ell for single groups (GM proof of Prop. 4.6, from BHR tables).  Used only in a
# variant, to show which exceptions they remove.
GM_SPECIAL_ELL = {
    ("L", 4, 4): 9,
    ("L", 4, 5): 11,
    ("L", 5, 3): 10,
    ("L", 6, 2): 7,
    ("L", 7, 2): 10,
    ("L", 8, 2): 13,
    ("S", 8, 2): 11,
}


def classical_valid(t, n, q, p):
    """True if (t, n, q) is a simple group and is the representative we keep under the standard
    isomorphisms (smaller dimension wins; L preferred).  The small isomorphisms with alternating
    groups are removed here too (A5 = L2(4) = L2(5), A6 = L2(9), A8 = L4(2)), and L3(2) = L2(7),
    S4(3) = U4(2)."""
    if t == "L":
        if n < 2:
            return False
        if n == 2:
            return q not in (2, 3, 4, 5, 9)
        if (n, q) in ((3, 2), (4, 2)):
            return False
        return True
    if t == "U":
        return n >= 3 and (n, q) != (3, 2)
    if t == "S":
        if n % 2 or n < 4:
            return False
        if n == 4 and q in (2, 3):
            return False  # S4(2) = S6 not simple; S4(3) = U4(2)
        return True
    if t == "O":
        return n % 2 == 1 and n >= 7 and p % 2 == 1
    if t in ("O+", "O-"):
        return n % 2 == 0 and n >= 8
    raise ValueError(t)


def classical_order_parts(t, n, q):
    """Return (factors, divisor) with |S| = prod(factors) // divisor.  Every factor except the
    first is of the form q^i - 1 or q^i + 1 (recorded as (i, sign)); the first is a power of q
    recorded as the exponent."""
    if t == "L":
        e = n * (n - 1) // 2
        cyc = [(i, -1) for i in range(2, n + 1)]
        div = gcd(n, q - 1)
    elif t == "U":
        e = n * (n - 1) // 2
        cyc = [(i, -1 if i % 2 == 0 else +1) for i in range(2, n + 1)]
        div = gcd(n, q + 1)
    elif t in ("S", "O"):
        m = n // 2
        e = m * m
        cyc = [(2 * i, -1) for i in range(1, m + 1)]
        div = gcd(2, q - 1) if t == "S" else 2
    elif t in ("O+", "O-"):
        m = n // 2
        e = m * (m - 1)
        s = -1 if t == "O+" else +1
        cyc = [(m, s)] + [(2 * i, -1) for i in range(1, m)]
        div = gcd(4, q**m + s)
    else:
        raise ValueError(t)
    return e, cyc, div


def order_from_parts(q, e, cyc, div):
    N = q**e
    for i, s in cyc:
        N *= q**i + s
    assert N % div == 0
    return N // div


def classical_order(t, n, q):
    return order_from_parts(q, *classical_order_parts(t, n, q))


def classical_out(t, n, q, p, f):
    """|Out(S)|."""
    if t == "L":
        return (gcd(2, q - 1) if n == 2 else 2 * gcd(n, q - 1)) * f
    if t == "U":
        return gcd(n, q + 1) * 2 * f
    if t == "S":
        return 2 * f if (n == 4 and p == 2) else gcd(2, q - 1) * f
    if t == "O":
        return 2 * f
    if t == "O+":
        m = n // 2
        return gcd(4, q**m - 1) * (6 if m == 4 else 2) * f
    if t == "O-":
        m = n // 2
        return gcd(4, q**m + 1) * 2 * f
    raise ValueError(t)


def classical_out_nonfield_taumax(t, n):
    """Largest tau(a) where |Out| = a * f (f = field degree), over all q.  Used in tail bounds,
    with tau(a f) <= tau(a) tau(f)."""
    from sympy import divisor_count, divisors

    if t in ("L", "U"):
        if t == "L" and n == 2:
            return 2
        return max(int(divisor_count(2 * d)) for d in divisors(n))
    if t in ("S", "O"):
        return 2
    if t == "O+":
        return 8 if n == 8 else 4
    if t == "O-":
        return 4
    raise ValueError(t)


def classical_m1(t, n, q, p):
    """Smallest index of a proper subgroup (KL Table 5.2.A, with the U_n(2) correction)."""
    if t == "L":
        if n == 2:
            return {5: 5, 7: 7, 9: 6, 11: 11}.get(q, q + 1)
        if (n, q) == (4, 2):
            return 8
        return (q**n - 1) // (q - 1)
    if t == "U":
        if n == 3:
            return 50 if q == 5 else q**3 + 1
        if n == 4:
            return (q + 1) * (q**3 + 1)
        if q == 2 and n % 2 == 0:
            return 2 ** (n - 1) * (2**n - 1) // 3
        return (q**n - (-1) ** n) * (q ** (n - 1) - (-1) ** (n - 1)) // (q * q - 1)
    if t == "S":
        m = n // 2
        if (m, q) == (2, 3):
            return 27
        if q == 2:
            return 2 ** (m - 1) * (2**m - 1)
        return (q**n - 1) // (q - 1)
    if t == "O":
        m = (n - 1) // 2
        if q == 3:
            return 3**m * (3**m - 1) // 2
        return (q ** (2 * m) - 1) // (q - 1)
    if t == "O+":
        m = n // 2
        if q == 2:
            return 2 ** (m - 1) * (2**m - 1)
        if q == 3:
            return 3 ** (m - 1) * (3**m - 1) // 2
        return (q**m - 1) * (q ** (m - 1) + 1) // (q - 1)
    if t == "O-":
        m = n // 2
        return (q**m + 1) * (q ** (m - 1) - 1) // (q - 1)
    raise ValueError(t)


def classical_m1_candidates(t, n, q):
    """Indices of explicit subgroups (point and non-degenerate-point stabilizers) that any value
    of m1 must not exceed.  Used as a consistency check on classical_m1."""
    c = []
    if t == "L":
        c.append((q**n - 1) // (q - 1))
    elif t == "U":
        s = (-1) ** n
        c.append((q**n - s) * (q ** (n - 1) + s) // (q * q - 1))  # isotropic points
        c.append(q ** (n - 1) * (q**n - s) // (q + 1))  # non-isotropic points
    elif t == "S":
        c.append((q**n - 1) // (q - 1))
        if q % 2 == 0:
            m = n // 2
            c.append(q**m * (q**m - 1) // 2)  # O^-_{2m}(q)
    elif t == "O":
        m = (n - 1) // 2
        c.append((q ** (2 * m) - 1) // (q - 1))
        c.append(q**m * (q**m - 1) // 2)
        c.append(q**m * (q**m + 1) // 2)
    elif t in ("O+", "O-"):
        m = n // 2
        e = 1 if t == "O+" else -1
        c.append((q**m - e) * (q ** (m - 1) + e) // (q - 1))  # singular points
        if q % 2 == 0:
            c.append(q ** (m - 1) * (q**m - e))
        else:
            c.append(q ** (m - 1) * (q**m - e) // 2)
    return c


def classical_tail_m1(t, n):
    """(c, e) with m1 >= c q^e for every q > 4096 (general formula, no small exceptions)."""
    if t == "L":
        return (1, n - 1)
    if t == "U":
        if n == 3:
            return (1, 3)
        if n == 4:
            return (1, 4)
        return (0.5, 2 * n - 3)
    if t == "S":
        return (1, n - 1)
    if t in ("O", "O+", "O-"):
        return (1, n - 2)
    raise ValueError(t)


def classical_name(t, n, q):
    if t == "O+":
        return f"O{n}+({q})"
    if t == "O-":
        return f"O{n}-({q})"
    return f"{t}{n}({q})"


# ---------------------------------------------------------------------------------------------
# exceptional groups.  GM Table 5: C (ell <= C + log2 log2 q), r (|G| <= q^r), m1.


def _exc(order_parts, out, m1, valid, C, r, A, tail):
    return dict(order_parts=order_parts, out=out, m1=m1, valid=valid, C=C, r=r, A=A, tail=tail)


def _p(e, cyc, div=lambda q: 1):
    return lambda q: (e, cyc, div(q))


EXCEPTIONAL = {
    "Sz": _exc(
        _p(2, [(2, +1), (1, -1)]),
        lambda q, p, f: f,
        lambda q: q**2 + 1,
        lambda q, p, f: p == 2 and f % 2 == 1 and f >= 3,
        C=4, r=6, A=1, tail=(1, 2),
    ),
    "2G2": _exc(
        _p(3, [(3, +1), (1, -1)]),
        lambda q, p, f: f,
        lambda q: q**3 + 1,
        lambda q, p, f: p == 3 and f % 2 == 1 and f >= 3,
        C=5, r=8, A=1, tail=(1, 3),
    ),
    "G2": _exc(
        _p(6, [(6, -1), (2, -1)]),
        lambda q, p, f: f * (2 if p == 3 else 1),
        lambda q: {3: 351, 4: 416}.get(q, (q**6 - 1) // (q - 1)),
        lambda q, p, f: q >= 3,
        C=11, r=14, A=2, tail=(1, 5),
    ),
    "3D4": _exc(
        # q^8+q^4+1 = (q^12-1)/(q^4-1): written as a cyclotomic product below
        lambda q: (12, [("3D4", 0)], 1),
        lambda q, p, f: 3 * f,
        lambda q: (q + 1) * (q**8 + q**4 + 1),
        lambda q, p, f: q >= 2,
        C=12, r=29, A=2, tail=(1, 9),
    ),
    "F4": _exc(
        _p(24, [(12, -1), (8, -1), (6, -1), (2, -1)]),
        lambda q, p, f: f * (2 if p == 2 else 1),
        lambda q: (q**4 + 1) * (q**12 - 1) // (q - 1),
        lambda q, p, f: q >= 2,
        C=19, r=52, A=2, tail=(1, 15),
    ),
    "2F4": _exc(
        _p(12, [(6, +1), (4, -1), (3, +1), (1, -1)]),
        lambda q, p, f: f,
        lambda q: (q**6 + 1) * (q + 1) * (q**3 + 1),
        lambda q, p, f: p == 2 and f % 2 == 1 and f >= 3,
        C=9, r=28, A=1, tail=(1, 10),
    ),
    "E6": _exc(
        _p(36, [(i, -1) for i in (2, 5, 6, 8, 9, 12)], lambda q: gcd(3, q - 1)),
        lambda q, p, f: 2 * gcd(3, q - 1) * f,
        lambda q: (q**9 - 1) * (q**8 + q**4 + 1) // (q - 1),
        lambda q, p, f: q >= 2,
        C=27, r=78, A=4, tail=(1, 16),
    ),
    "2E6": _exc(
        _p(36, [(i, -1 if i % 2 == 0 else +1) for i in (2, 5, 6, 8, 9, 12)], lambda q: gcd(3, q + 1)),
        lambda q, p, f: gcd(3, q + 1) * 2 * f,
        lambda q: (q**12 - 1) * (q**6 - q**3 + 1) * (q**4 + 1) // (q - 1),
        lambda q, p, f: q >= 2,
        C=25, r=82, A=4, tail=(0.5, 21),
    ),
    "E7": _exc(
        _p(63, [(i, -1) for i in (2, 6, 8, 10, 12, 14, 18)], lambda q: gcd(2, q - 1)),
        lambda q, p, f: gcd(2, q - 1) * f,
        lambda q: (q**14 - 1) * (q**9 + 1) * (q**5 + 1) // (q - 1),
        lambda q, p, f: q >= 2,
        C=50, r=133, A=2, tail=(1, 27),
    ),
    "E8": _exc(
        _p(120, [(i, -1) for i in (2, 8, 12, 14, 18, 20, 24, 30)]),
        lambda q, p, f: f,
        lambda q: (q**30 - 1) * (q**12 + 1) * (q**10 + 1) * (q**6 + 1) // (q - 1),
        lambda q, p, f: q >= 2,
        C=166, r=248, A=1, tail=(1, 57),
    ),
}


def exc_factors(q, e, cyc):
    """Expand the cyclotomic description into integer factors (excluding the q-power)."""
    out = []
    for i, s in cyc:
        if i == "3D4":
            out += [q**8 + q**4 + 1, q**6 - 1, q**2 - 1]
        else:
            out.append(q**i + s)
    return out


def exceptional_order(name, q):
    e, cyc, div = EXCEPTIONAL[name]["order_parts"](q)
    N = q**e
    for x in exc_factors(q, e, cyc):
        N *= x
    assert N % div == 0
    return N // div


# ---------------------------------------------------------------------------------------------
# sporadic groups and the Tits group: GM Table 1 (order, smallest indices, ell <= ...), |Out|,
# and whether the paper says TomLib has the table of marks.

SPORADIC = [
    # name, order, GM minimal indices, GM ell bound, |Out|, has TOM (per paper section 7.1)
    ("M11", 7920, [11], 5, 1, True),
    ("M12", 95040, [12, 66], 8, 2, True),
    ("M22", 443520, [22, 77], 7, 2, True),
    ("M23", 10200960, [23, 253], 7, 1, True),
    ("M24", 244823040, [24, 276], 9, 1, True),
    ("J1", 175560, [266], 7, 1, True),
    ("J2", 604800, [100], 9, 2, True),
    ("HS", 44352000, [100], 10, 2, True),
    ("J3", 50232960, [6156], 8, 2, True),
    ("McL", 898128000, [275], 10, 2, True),
    ("He", 4030387200, [2058], 10, 2, False),
    ("Ru", 145926144000, [4060], 15, 1, False),
    ("Suz", 448345497600, [1782], 16, 2, False),
    ("ON", 460815505920, [122760], 9, 2, False),
    ("Co3", 495766656000, [276], 14, 1, False),
    ("Co2", 42305421312000, [2300], 11, 1, False),
    ("Fi22", 64561751654400, [3510], 13, 2, False),
    ("HN", 273030912000000, [114000], 14, 2, False),  # GM value; the true index of A12 is 1140000
    ("Ly", 51765179004000000, [8835156], 9, 1, False),
    ("Th", 90745943887872000, [143127000], 16, 1, False),
    ("Fi23", 4089470473293004800, [31671], 14, 1, False),
    ("Co1", 4157776806543360000, [98280], 22, 1, False),
    ("J4", 86775571046077562880, [173067389], 13, 1, False),
    ("Fi24'", 1255205709190661721292800, [306936], 22, 2, False),
    ("B", 4154781481226426191177580544000000, [13571955000], 30, 1, False),
    # GM Table 1 prints 972394611420091860000 for the Monster, which has one digit too many;
    # |M|/|2.B| = 97239461142009186000.  We use the correct (smaller, so safer) value.
    ("M", 808017424794512875886459904961710757005754368000000000, [97239461142009186000], 43, 1, False),
    ("Tits", 17971200, [1600], 6, 2, False),
]

# The Monster index check is done in scan.py: |M| / (2 |B|) must equal the index used above.
