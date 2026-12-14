"""Shared helpers for the almost-simple bounds (ideas/05-almost-simple-all.md).

Everything here is standard-library Python. Integer arithmetic is exact; the only floating
point quantities are logarithms inside Robin's bound B(x), evaluated in double precision and
then padded by a relative safety margin (see B()).
"""
from math import gcd, log, isqrt
import random

EGAMMA = 1.7810724179901979  # e^gamma, gamma = Euler-Mascheroni
SAFE = 1.0 + 1e-9            # relative padding on every floating upper bound


def B(x):
    """Robin's unconditional bound: sigma(n)/n <= B(n) (Robin 1984, Theoreme 2), n >= 3.
    B(1) = 1, B(2) = 3/2. Increasing for x >= 6.23."""
    if x == 1:
        return 1.0
    if x == 2:
        return 1.5
    ll = log(log(x))
    return (EGAMMA * ll + 0.6483 / ll) * SAFE


def B_gm(x):
    """The cruder (e^gamma + 1) ln ln x used by Garonzi-Margolis Lemma 2.3 (valid as an upper
    bound for J(M) when |M| >= 7, see their Lemma 2.3 proof)."""
    return (EGAMMA + 1.0) * log(log(x)) * SAFE


# ---------- factorisation (Miller-Rabin + Pollard-Brent) ----------
_SMALL = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71]


def is_prime(n):
    if n < 2:
        return False
    for p in _SMALL:
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in _SMALL[:13]:  # deterministic far beyond 3.3e24; probabilistic above
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def _rho(n):
    if n % 2 == 0:
        return 2
    while True:
        y, c, m = random.randrange(1, n), random.randrange(1, n), 128
        g = r = q = 1
        while g == 1:
            x = y
            for _ in range(r):
                y = (y * y + c) % n
            k = 0
            while k < r and g == 1:
                ys = y
                for _ in range(min(m, r - k)):
                    y = (y * y + c) % n
                    q = q * abs(x - y) % n
                g = gcd(q, n)
                k += m
            r *= 2
        if g == n:
            g = 1
            while g == 1:
                ys = (ys * ys + c) % n
                g = gcd(abs(x - ys), n)
        if g != n:
            return g


def factor(n, out=None):
    """Return dict prime -> exponent."""
    if out is None:
        out = {}
    if n == 1:
        return out
    for p in _SMALL:
        while n % p == 0:
            out[p] = out.get(p, 0) + 1
            n //= p
    if n == 1:
        return out
    if is_prime(n):
        out[n] = out.get(n, 0) + 1
        return out
    d = _rho(n)
    factor(d, out)
    factor(n // d, out)
    return out


def factor_product(parts):
    """Factor a product given as a list of integers (factor each, merge)."""
    f = {}
    for x in parts:
        for p, e in factor(x).items():
            f[p] = f.get(p, 0) + e
    return f


def merge(f, g, sign=1):
    h = dict(f)
    for p, e in g.items():
        h[p] = h.get(p, 0) + sign * e
        if h[p] == 0:
            del h[p]
        assert h.get(p, 0) >= 0, "negative exponent"
    return h


def value(f):
    v = 1
    for p, e in f.items():
        v *= p ** e
    return v


def tau(f):
    t = 1
    for e in f.values():
        t *= e + 1
    return t


def sigma_ratio_upper(f):
    """sigma(n)/n < prod p/(p-1) ; exact sigma(n)/n returned as float upper bound."""
    from fractions import Fraction
    r = Fraction(1)
    for p, e in f.items():
        r *= Fraction(p ** (e + 1) - 1, (p - 1) * p ** e)
    return float(r) * SAFE


def prime_power(q):
    """Return (p, f) with q = p^f, or None."""
    if q < 2:
        return None
    f = factor(q)
    if len(f) != 1:
        return None
    (p, e), = f.items()
    return p, e


def prime_powers_upto(N):
    sieve = bytearray([1]) * (N + 1)
    sieve[0] = sieve[1] = 0
    for i in range(2, isqrt(N) + 1):
        if sieve[i]:
            sieve[i * i::i] = bytearray(len(sieve[i * i::i]))
    out = []
    for p in range(2, N + 1):
        if sieve[p]:
            x, f = p, 1
            while x <= N:
                out.append((x, p, f))
                x *= p
                f += 1
    out.sort()
    return out


def omega(n):
    """number of distinct prime divisors"""
    return len(factor(n)) if n > 1 else 0
