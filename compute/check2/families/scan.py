#!/usr/bin/env python3
"""Independent family-by-family scan of the condition

        (J(S) - 1) * tau(|Out(S)|) < 1

for every nonabelian simple group S of order above 10^7, using only the explicit upper bounds on
J(S) - 1 of Garonzi--Margolis (arXiv:2509.25118v2, "GM").  See README.md for the method and for
every choice made where GM leaves room.

All logarithms are evaluated in interval arithmetic (mpmath.iv, 40 digits) and only the upper
endpoint is used, so every reported bound is a rigorous upper bound.  Integers (orders, indices,
counts) are exact.

Run:  python3 scan.py            (writes results/*.csv and results/summary.txt)
"""

import csv
import os
import sys
import time
from fractions import Fraction
from functools import lru_cache
from math import gcd, isqrt, factorial

import mpmath
from mpmath import iv
from sympy import cyclotomic_poly, divisor_count, factorint, primefactors, divisors

import fsg

iv.dps = 40
HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, "results")
os.makedirs(RES, exist_ok=True)

ORDER_MIN = 10**7  # the scan covers |S| > 10^7
QMAX = 4096  # q <= QMAX checked group by group (classical dim <= 12, exceptional, dim >= 13)
QMAX_L2 = 2**20  # L2(q) checked group by group up to here
NMAX = 60  # classical groups of dimension 13..NMAX checked group by group for q <= QMAX

# ---------------------------------------------------------------------------------------------
# rigorous helpers

EG = iv.exp(iv.euler)  # e^gamma
EG1 = EG + 1  # e^gamma + 1, GM's constant in B_n (Corollary 2.5, Lemmas 4.3, 4.4)
ROBIN_C = iv.mpf("0.6483")  # GM's rounding of Robin's 0.6482...
LN2 = iv.log(2)


def ivq(num, den=1):
    return iv.mpf(num) / iv.mpf(den)


def lnln(num, den=1):
    return iv.log(iv.log(ivq(num, den)))


def F_gm(num, den=1):
    """(e^gamma + 1) ln ln x, the per-subgroup bound GM use for J(M) (Lemma 2.3)."""
    return EG1 * lnln(num, den)


def F_robin(num, den=1):
    """Robin's bound B(x) = e^gamma ln ln x + 0.6483/ln ln x (GM eq. (2.1)); used in a variant."""
    L = lnln(num, den)
    return EG * L + ROBIN_C / L


def log2log2(q):
    return iv.log(iv.log(iv.mpf(q)) / LN2) / LN2


def ub(x):
    """Upper endpoint of an interval, as an mpf."""
    return x.b


def floor_ub(x):
    """floor of the upper endpoint (a valid upper bound for an integer that is <= x)."""
    return int(mpmath.floor(x.b))


@lru_cache(maxsize=None)
def tau(n):
    return int(divisor_count(n))


@lru_cache(maxsize=None)
def omega(n):
    """Number of distinct prime divisors (GM write pi(k))."""
    return len(primefactors(n)) if n > 1 else 0


# ---------------------------------------------------------------------------------------------
# factoring group orders through cyclotomic values (for tau(|G|) and sigma(|G|)/|G|)


@lru_cache(maxsize=None)
def factor_int(n):
    return dict(factorint(n))


@lru_cache(maxsize=None)
def cyc_value(d, q):
    return int(cyclotomic_poly(d, q))


def factor_q_pm(q, i, s):
    """Factorization of q^i + s (s = +1 or -1) as a dict."""
    if s == -1:
        ds = divisors(i)
    else:
        ds = [d for d in divisors(2 * i) if i % d != 0]
    out = {}
    for d in ds:
        for p, e in factor_int(cyc_value(d, q)).items():
            out[p] = out.get(p, 0) + e
    return out


def factor_order(q, p, f, e, factors_pm, div, order):
    """factors_pm: list of (i, s).  Returns dict prime -> exponent of |S|."""
    fac = {p: f * e}
    for i, s in factors_pm:
        for r, a in factor_q_pm(q, i, s).items():
            fac[r] = fac.get(r, 0) + a
    for r, a in factor_int(div).items():
        fac[r] -= a
    N = 1
    for r, a in fac.items():
        N *= r**a
    assert N == order, "factorization does not reproduce the order"
    return fac


def tau_from_fac(fac):
    t = 1
    for a in fac.values():
        t *= a + 1
    return t


def sigma_ratio(fac):
    """sigma(N)/N as an exact Fraction."""
    r = Fraction(1)
    for p, a in fac.items():
        r *= Fraction(p ** (a + 1) - 1, (p - 1) * p**a)
    return r


def classical_factors_pm(t, n, q):
    e, cyc, div = fsg.classical_order_parts(t, n, q)
    return e, cyc, div


def exc_factors_pm(name, q):
    e, cyc, div = fsg.EXCEPTIONAL[name]["order_parts"](q)
    out = []
    for i, s in cyc:
        if i == "3D4":
            # q^8+q^4+1 = Phi3 Phi6 Phi12 = (q^12-1)(q^2-1)/((q^6-1)(q^4-1)) ; handle directly
            out += [("raw", q**8 + q**4 + 1), (6, -1), (2, -1)]
        else:
            out.append((i, s))
    return e, out, div


def factor_exc_order(name, q, p, f, order):
    e, parts, div = exc_factors_pm(name, q)
    fac = {p: f * e}
    for item in parts:
        if item[0] == "raw":
            d = factor_int(item[1])
        else:
            d = factor_q_pm(q, item[0], item[1])
        for r, a in d.items():
            fac[r] = fac.get(r, 0) + a
    for r, a in factor_int(div).items():
        fac[r] -= a
    N = 1
    for r, a in fac.items():
        N *= r**a
    assert N == order
    return fac


# ---------------------------------------------------------------------------------------------
# the GM bounds


def bound_Bn(order, indices, ell, F):
    """GM Corollary 2.5 with B_n:  sum_{i<n} F(|G|/m_i)/m_i + (ell-n+1) F(|G|/m_n)/m_n."""
    n = len(indices)
    s = iv.mpf(0)
    for m in indices[:-1]:
        s += F(order, m) / m
    m = indices[-1]
    s += (ell - n + 1) * F(order, m) / m
    return s


# ---------------------------------------------------------------------------------------------
# record keeping

ROWS = []  # every group of order > 10^7 that is checked one by one, with product >= 1e-4 kept


def record(family, name, order, out, ell, m1, bound, extra=None, keep_always=False):
    t = tau(out)
    p_tau = ub(bound * t)
    p_max2 = ub(bound * max(2, t))
    row = dict(
        family=family,
        name=name,
        log10_order=float(mpmath.log10(order)),
        out=out,
        tau_out=t,
        ell=ell,
        m1=m1,
        bound=ub(bound),
        prod_tau=p_tau,
        prod_max2tau=p_max2,
    )
    if extra:
        row.update(extra)
    if keep_always or p_tau >= mpmath.mpf("1e-4"):
        ROWS.append(row)
    return row


FAMILY_MAX = {}  # family -> (product, name)
FAMILY_COUNT = {}


def note_family(row):
    fam = row["family"]
    FAMILY_COUNT[fam] = FAMILY_COUNT.get(fam, 0) + 1
    if row["prod_tau"] < 1:
        if fam not in FAMILY_MAX or row["prod_tau"] > FAMILY_MAX[fam][0]:
            FAMILY_MAX[fam] = (row["prod_tau"], row["name"])


# ---------------------------------------------------------------------------------------------
# families


def scan_alternating():
    """GM Prop. 3.2: J(A_n) < 4/3 for n >= 9.  Out(A_n) = C2 for n >= 7, tau = 2."""
    rows = []
    n = 5
    while factorial(n) // 2 <= ORDER_MIN:
        n += 1
    # n is now the smallest degree with |A_n| > 10^7 (n = 11)
    bound = iv.mpf(1) / 3  # J(A_n) - 1 < 1/3 for every n >= 9
    row = record("alternating", f"A_n, n>={n}", factorial(n) // 2, 2, None, n, bound, keep_always=True)
    note_family(row)
    return n


def scan_sporadic(F):
    out = []
    for name, order, idx, ell, outo, tom in fsg.SPORADIC:
        if order <= ORDER_MIN:
            continue
        b = bound_Bn(order, idx, ell, F)
        row = record("sporadic", name, order, outo, ell, idx[0], b,
                     extra=dict(has_tom=tom, n_in_Bn=len(idx), keep_in_csv=True), keep_always=True)
        if not tom:
            note_family(row)
        out.append(row)
    return out


def L2_bound(q, p, f, F):
    order = fsg.classical_order("L", 2, q)
    d = gcd(2, q - 1)
    ell = fsg.GM_TABLE3["L"][2] + omega(f)
    m1 = fsg.classical_m1("L", 2, q, p)
    if f % 2 == 1:
        m2 = q * (q - 1) // 2  # D_{2(q+1)/d}
    else:
        r = isqrt(q)
        assert r * r == q
        m2 = r * (q + 1) // d  # PGL2(sqrt q)
    b = bound_Bn(order, [m1, m2], ell, F)
    return order, ell, m1, m2, b


def scan_L2(F, qmax=QMAX_L2):
    pp = fsg.prime_powers_upto(qmax)
    n_checked = 0
    worst = None
    for q, p, f in pp:
        if not fsg.classical_valid("L", 2, q, p):
            continue
        order = fsg.classical_order("L", 2, q)
        if order <= ORDER_MIN:
            continue
        order, ell, m1, m2, b = L2_bound(q, p, f, F)
        out = fsg.classical_out("L", 2, q, p, f)
        row = record("L2", f"L2({q})", order, out, ell, m1, b, extra=dict(m2=m2))
        note_family(row)
        n_checked += 1
    return n_checked


def classical_small_bound(t, n, q, p, f, F, special=False):
    order = fsg.classical_order(t, n, q)
    m1 = fsg.classical_m1(t, n, q, p)
    ell = fsg.GM_TABLE3[t][n] + omega(f)
    if special and (t, n, q) in fsg.GM_SPECIAL_ELL:
        ell = fsg.GM_SPECIAL_ELL[(t, n, q)]
    b = ell * F(order, m1) / m1
    return order, m1, ell, b


def scan_classical_small(F):
    """Dimension 3..12 (L2 separately), every q <= QMAX."""
    pp = fsg.prime_powers_upto(QMAX)
    n_checked = 0
    for t in fsg.CLASSICAL_TYPES:
        for n in sorted(fsg.GM_TABLE3[t]):
            if t == "L" and n == 2:
                continue
            for q, p, f in pp:
                if not fsg.classical_valid(t, n, q, p):
                    continue
                order = fsg.classical_order(t, n, q)
                if order <= ORDER_MIN:
                    continue
                order, m1, ell, b = classical_small_bound(t, n, q, p, f, F)
                # consistency checks on m1 and the order bound used in the tails
                assert m1 <= min(fsg.classical_m1_candidates(t, n, q)), (t, n, q)
                assert order <= q ** (n * n)
                out = fsg.classical_out(t, n, q, p, f)
                row = record("classical n<=12", fsg.classical_name(t, n, q), order, out, ell, m1, b,
                             extra=dict(type=t, n=n, q=q))
                note_family(row)
                n_checked += 1
    return n_checked


def exc_bound(name, q, p, f, F):
    E = fsg.EXCEPTIONAL[name]
    order = fsg.exceptional_order(name, q)
    m1 = E["m1"](q)
    ell = floor_ub(E["C"] + log2log2(q))  # GM Table 5: ell - log2 log2 q <= C
    b = ell * F(order, m1) / m1
    return order, m1, ell, b


def scan_exceptional(F):
    pp = fsg.prime_powers_upto(QMAX)
    n_checked = 0
    for name, E in fsg.EXCEPTIONAL.items():
        for q, p, f in pp:
            if not E["valid"](q, p, f):
                continue
            order = fsg.exceptional_order(name, q)
            if order <= ORDER_MIN:
                continue
            assert order <= q ** E["r"]
            c, e = E["tail"]
            if q > 4:  # the small exceptions G2(3), G2(4) are not in the tail anyway
                assert E["m1"](q) >= c * q**e
            order, m1, ell, b = exc_bound(name, q, p, f, F)
            out = E["out"](q, p, f)
            row = record("exceptional", f"{name}({q})", order, out, ell, m1, b, extra=dict(type=name, q=q))
            note_family(row)
            n_checked += 1
    return n_checked


def large_dim_types(n):
    ts = ["L", "U"]
    if n % 2 == 0:
        ts += ["S", "O+", "O-"]
    else:
        ts += ["O"]
    return ts


def large_dim_bound(t, n, q, p, f, F, use_tau_order="auto", k_rule="GM4.3"):
    """GM Lemma 4.3 (with ell <= min(q^{3 delta n}, tau(|G|))) and GM Lemma 4.4; take the min."""
    order = fsg.classical_order(t, n, q)
    m1 = fsg.classical_m1(t, n, q, p)
    delta = 2 if t == "U" else 1
    X = q ** (3 * delta * n)
    l2l2 = log2log2(q)
    if k_rule == "GM4.3":
        k43 = floor_ub(iv.mpf(3) / 2 * n + 14 * iv.sqrt(n) + 12 + l2l2)
    else:  # Lemma 4.1 + 4.2 before GM's simplification:  3n/2 + 4d(n) + pi(n) + l2l2 + 3log2 n + 8, plus 4
        k43 = floor_ub(iv.mpf(3) / 2 * n + 4 * tau(n) + omega(n) + l2l2 + 3 * iv.log(n) / LN2 + 8) + 4
    k44 = floor_ub(2 * iv.exp(iv.mpf("5.2") * iv.log(n)) + n * l2l2)
    Fv = F(order, m1)
    A_X = (iv.mpf(k43) / m1 + ivq(X * X, order)) * Fv
    B = iv.mpf(k44) / m1 * Fv
    used_tau_order = False
    best = A_X if ub(A_X) <= ub(B) else B
    which = "L4.3(ell<=X)" if best is A_X else "L4.4"
    out = fsg.classical_out(t, n, q, p, f)
    need = ub(best) * tau(out) > mpmath.mpf("0.01")
    if use_tau_order is True or (use_tau_order == "auto" and need and q <= 16 and n <= 16):
        e, cyc, div = fsg.classical_order_parts(t, n, q)
        fac = factor_order(q, p, f, e, cyc, div, order)
        tg = tau_from_fac(fac)
        ellp = min(X, tg)
        A_T = (iv.mpf(k43) / m1 + ivq(X * ellp, order)) * Fv
        used_tau_order = True
        if ub(A_T) < ub(best):
            best = A_T
            which = "L4.3(ell<=tau|G|)"
    return order, m1, k43, k44, best, which, used_tau_order


def scan_classical_large(F, k_rule="GM4.3"):
    pp = fsg.prime_powers_upto(QMAX)
    n_checked = 0
    n_tau = 0
    for n in range(13, NMAX + 1):
        for t in large_dim_types(n):
            for q, p, f in pp:
                if not fsg.classical_valid(t, n, q, p):
                    continue
                order, m1, k43, k44, b, which, ut = large_dim_bound(t, n, q, p, f, F, k_rule=k_rule)
                assert m1 >= q ** (n - 2)  # used in the tail bound
                assert order <= q ** (n * n)
                out = fsg.classical_out(t, n, q, p, f)
                row = record("classical n>=13", fsg.classical_name(t, n, q), order, out, k43, m1, b,
                             extra=dict(type=t, n=n, q=q, k44=k44, lemma=which))
                note_family(row)
                n_checked += 1
                n_tau += ut
    return n_checked, n_tau


# ---------------------------------------------------------------------------------------------
# tails: decreasing upper bounds beyond the ranges checked one by one


def tail_classical_small(t, n, q0=QMAX):
    """sup over q >= q0 of tau(|Out|) * ell * F(|G|/m1)/m1 for classical type t, dimension n<=12.
    tau(|Out|) <= A * 2 sqrt(log2 q); ell <= C + log2 log2 q; |G| <= q^{n^2}; m1 >= c q^e."""
    A = fsg.classical_out_nonfield_taumax(t, n)
    C = fsg.GM_TABLE3[t][n]
    c, e = fsg.classical_tail_m1(t, n)
    lq = iv.log(iv.mpf(q0))
    val = A * 2 * iv.sqrt(lq / LN2) * (C + log2log2(q0)) * EG1 * iv.log(n * n * lq) / (iv.mpf(c) * iv.mpf(q0) ** e)
    return val, e, C


def tail_exceptional(name, q0=QMAX):
    E = fsg.EXCEPTIONAL[name]
    c, e = E["tail"]
    lq = iv.log(iv.mpf(q0))
    val = E["A"] * 2 * iv.sqrt(lq / LN2) * (E["C"] + log2log2(q0)) * EG1 * iv.log(E["r"] * lq) / (iv.mpf(c) * iv.mpf(q0) ** e)
    return val, e, E["C"]


def tail_L2(q0=QMAX_L2):
    """B_2 bound with m1 >= q, m2 >= q^{3/2}/2, ell - 1 <= 4 + log2 log2 q, |G| <= q^3,
    tau(|Out|) <= 2 * 2 sqrt(log2 q)."""
    lq = iv.log(iv.mpf(q0))
    Q = iv.mpf(q0)
    first = 4 * iv.sqrt(lq / LN2) * EG1 * iv.log(3 * lq) / Q
    bracket = 1 + 2 * (4 + log2log2(q0)) / iv.sqrt(Q)
    return first * bracket


def tail_large_dim_q(n, q0=QMAX):
    """GM Lemma 4.4 with m1 >= q^{n-2}, |G| <= q^{n^2}, all types of dimension n, q >= q0."""
    A = max(max(tau(2 * d) for d in divisors(n)), 4)
    lq = iv.log(iv.mpf(q0))
    k = 2 * iv.exp(iv.mpf("5.2") * iv.log(n)) + n * log2log2(q0)
    return A * 2 * iv.sqrt(lq / LN2) * k * EG1 * iv.log(n * n * lq) / iv.mpf(q0) ** (n - 2)


def tail_large_dim_n(n):
    """U(n) = 4 sqrt(n) * 2 * 2 n^5.2 * (e^g+1) ln(n^2 ln 2) / 2^{n-2}: bounds the Lemma 4.4
    product for dimension n and every q >= 2 (tau(|Out|) <= max(2 tau(n), 4) 2 sqrt(log2 q)
    <= 4 sqrt(n) 2 sqrt(log2 q)); decreasing in n for n >= 10."""
    nn = iv.mpf(n)
    return 4 * iv.sqrt(nn) * 2 * 2 * iv.exp(iv.mpf("5.2") * iv.log(nn)) * EG1 * iv.log(nn * nn * LN2) / iv.mpf(2) ** (n - 2)


# ---------------------------------------------------------------------------------------------
# count of simple groups of order <= 10^7 (completeness check against the paper's 97)


def count_small():
    names = []
    n = 5
    while factorial(n) // 2 <= ORDER_MIN:
        names.append(f"A{n}")
        n += 1
    pp = fsg.prime_powers_upto(10**4)
    for t in fsg.CLASSICAL_TYPES:
        for nn in range(2, 30):
            for q, p, f in pp:
                if not fsg.classical_valid(t, nn, q, p):
                    continue
                N = fsg.classical_order(t, nn, q)
                e, cyc, div = fsg.classical_order_parts(t, nn, q)
                # |S| * div increases with q and div <= max(nn, 4), so once |S| * div exceeds
                # 10^7 * max(nn, 4) no larger q gives |S| <= 10^7
                if N * div > ORDER_MIN * max(nn, 4):
                    break
                if N <= ORDER_MIN:
                    names.append(fsg.classical_name(t, nn, q))
    for name, E in fsg.EXCEPTIONAL.items():
        for q, p, f in pp:
            if not E["valid"](q, p, f):
                continue
            if fsg.exceptional_order(name, q) > ORDER_MIN * 3:
                break  # |S| * div increases with q, div <= 3
            if fsg.exceptional_order(name, q) <= ORDER_MIN:
                names.append(f"{name}({q})")
    for name, order, *_ in fsg.SPORADIC:
        if order <= ORDER_MIN:
            names.append(name)
    return names


# ---------------------------------------------------------------------------------------------
# variants for the groups near the threshold


def variants_for(row):
    """Recompute a group's bound under the alternative choices listed in README.md."""
    fam = row["family"]
    out = {}
    if fam == "classical n<=12":
        t, n, q = row["type"], row["n"], row["q"]
        p = list(factor_int(q))[0]
        f = factor_int(q)[p]
        order, m1, ell, b = classical_small_bound(t, n, q, p, f, F_robin)
        out["robin"] = ub(b) * row["tau_out"]
        order, m1, ell, b = classical_small_bound(t, n, q, p, f, F_gm, special=True)
        out["gm_special_ell"] = ub(b) * row["tau_out"]
        out["ell_special"] = ell
        e, cyc, div = fsg.classical_order_parts(t, n, q)
        fac = factor_order(q, p, f, e, cyc, div, order)
        s = sigma_ratio(fac)
        out["sigma_ratio"] = s
        ell0 = fsg.GM_TABLE3[t][n] + omega(f)
        out["sigma"] = Fraction(ell0) * s / m1 * row["tau_out"]  # exact rational
    elif fam == "exceptional":
        name, q = row["type"], row["q"]
        p = list(factor_int(q))[0]
        f = factor_int(q)[p]
        order, m1, ell, b = exc_bound(name, q, p, f, F_robin)
        out["robin"] = ub(b) * row["tau_out"]
        fac = factor_exc_order(name, q, p, f, order)
        s = sigma_ratio(fac)
        out["sigma_ratio"] = s
        out["sigma"] = Fraction(ell) * s / m1 * row["tau_out"]
    return out


# ---------------------------------------------------------------------------------------------


mpmath.mp.dps = 40  # so that interval endpoints convert to mpf without loss


def to_mpf(x):
    """Upper endpoint of an interval (or the number itself) as an mpf, without rounding."""
    if isinstance(x, type(iv.mpf(1))):
        return mpmath.mpf(x.b._mpi_[1])
    return mpmath.mpf(x)


def fmt(x, d=6):
    if isinstance(x, Fraction):
        return f"{float(x):.{d}g}"
    if isinstance(x, (int, str)) or x is None:
        return str(x)
    return mpmath.nstr(to_mpf(x), d)


def main():
    t0 = time.process_time()
    log = []

    def say(*a):
        s = " ".join(str(x) for x in a)
        print(s)
        log.append(s)

    # --- sanity checks on orders and data -----------------------------------------------------
    known = {
        ("L", 3, 11): 212427600, ("U", 4, 4): 1018368000, ("O+", 8, 2): 174182400,
        ("O-", 8, 2): 197406720, ("S", 8, 2): 47377612800, ("U", 6, 2): 9196830720,
        ("L", 6, 2): 20158709760, ("O+", 10, 2): 23499295948800, ("O", 7, 3): 4585351680,
        ("S", 6, 3): 4585351680, ("U", 5, 2): 13685760, ("L", 5, 2): 9999360,
        ("O+", 8, 3): 4952179814400, ("L", 3, 8): 16482816, ("L", 4, 4): 987033600,
        ("L", 7, 2): 163849992929280, ("U", 4, 3): 3265920, ("L", 2, 8): 504,
    }
    for (t, n, q), N in known.items():
        assert fsg.classical_order(t, n, q) == N, (t, n, q)
    known_exc = {("G2", 4): 251596800, ("3D4", 2): 211341312, ("Sz", 32): 32537600,
                 ("2G2", 27): 10073444472, ("F4", 2): 3311126603366400, ("2F4", 2): 35942400,
                 ("E6", 2): 214841575522005575270400, ("2E6", 2): 76532479683774853939200,
                 ("Sz", 8): 29120, ("G2", 3): 4245696}
    for (nm, q), N in known_exc.items():
        assert fsg.exceptional_order(nm, q) == N, (nm, q)
    Mo = [x for x in fsg.SPORADIC if x[0] == "M"][0]
    Bo = [x for x in fsg.SPORADIC if x[0] == "B"][0]
    assert Mo[1] % (2 * Bo[1]) == 0 and Mo[1] // (2 * Bo[1]) == Mo[2][0]
    HN = [x for x in fsg.SPORADIC if x[0] == "HN"][0]
    assert HN[1] // 239500800 == 1140000  # |HN|/|A12|; GM print 114000 (we keep GM's smaller value)
    say("order and data sanity checks passed")

    small = count_small()
    say(f"nonabelian simple groups of order <= 10^7 in this enumeration: {len(small)}")

    # --- main scan, GM's per-subgroup bound (e^gamma+1) ln ln ----------------------------------
    F = F_gm
    nA = scan_alternating()
    say(f"alternating: A_n for n >= {nA} have order > 10^7; GM Prop 3.2 gives J - 1 < 1/3, product < 2/3")
    spor = scan_sporadic(F)
    t1 = time.process_time()
    nL2 = scan_L2(F)
    t2 = time.process_time()
    say(f"L2(q): {nL2} groups with q <= 2^20 and order > 10^7 checked ({t2 - t1:.1f} s)")
    ncs = scan_classical_small(F)
    t3 = time.process_time()
    say(f"classical dim 3..12: {ncs} groups with q <= {QMAX} checked ({t3 - t2:.1f} s)")
    nex = scan_exceptional(F)
    t4 = time.process_time()
    say(f"exceptional: {nex} groups with q <= {QMAX} checked ({t4 - t3:.1f} s)")
    ncl, ntau = scan_classical_large(F)
    t5 = time.process_time()
    say(f"classical dim 13..{NMAX}: {ncl} groups with q <= {QMAX} checked; tau(|G|) computed for {ntau} ({t5 - t4:.1f} s)")

    # --- exceptions ----------------------------------------------------------------------------
    exc_tau = [r for r in ROWS if r["prod_tau"] >= 1 and not r.get("has_tom")]
    exc_max2 = [r for r in ROWS if r["prod_max2tau"] >= 1 and not r.get("has_tom")]
    tom_fail = [r for r in ROWS if r.get("has_tom") and r["prod_tau"] >= 1]
    tom_fail2 = [r for r in ROWS if r.get("has_tom") and r["prod_max2tau"] >= 1]
    say("")
    say(f"groups failing (bound * tau(|Out|)) < 1, excluding sporadics with a table of marks: {len(exc_tau)}")
    for r in sorted(exc_tau, key=lambda r: -r["prod_tau"]):
        say(f"   {r['name']:12s} |Out|={r['out']:3d} tau={r['tau_out']}  ell={r['ell']}  m1={r['m1']}  J-1<={fmt(r['bound'])}  product={fmt(r['prod_tau'])}")
    say(f"sporadics with a table of marks that fail the bound with tau: {[r['name'] for r in tom_fail]}")
    say(f"groups failing with max(2, tau) (excluding TOM sporadics): {len(exc_max2)}")
    extra2 = [r for r in exc_max2 if r not in exc_tau]
    for r in sorted(extra2, key=lambda r: -r["prod_max2tau"]):
        say(f"   extra: {r['name']:12s} |Out|={r['out']}  J-1<={fmt(r['bound'])}  product(max2)={fmt(r['prod_max2tau'])}")
    say(f"sporadics with a table of marks that fail with max(2,tau): {[r['name'] for r in tom_fail2]}")

    # --- closest non-exceptions ----------------------------------------------------------------
    ok = [r for r in ROWS if r["prod_tau"] < 1 and not r.get("has_tom") and r["family"] != "alternating"]
    ok.sort(key=lambda r: -r["prod_tau"])
    say("")
    say("closest non-exceptions (product with tau):")
    for r in ok[:12]:
        say(f"   {r['name']:12s} {r['family']:16s} |Out|={r['out']:3d} tau={r['tau_out']} ell={r['ell']} m1={r['m1']}  J-1<={fmt(r['bound'], 8)}  product={fmt(r['prod_tau'], 8)}")

    say("")
    say("largest product (with tau) among groups that pass, per family:")
    for fam, (v, nm) in FAMILY_MAX.items():
        say(f"   {fam:16s} {nm:12s} {fmt(v)}   ({FAMILY_COUNT[fam]} groups)")
    say("sporadic groups (GM Table 1 data, B_1 or B_2 as GM):")
    for r in spor:
        say(f"   {r['name']:6s} |Out|={r['out']} TOM={str(r['has_tom']):5s} J-1<={fmt(r['bound'], 5)}  product(tau)={fmt(r['prod_tau'], 5)}  product(max2)={fmt(r['prod_max2tau'], 5)}")

    # --- tails ---------------------------------------------------------------------------------
    say("")
    say(f"tails: decreasing upper bounds on the product, evaluated at q = {QMAX} (classical dim 3..12, exceptional)")
    tails = []
    for t in fsg.CLASSICAL_TYPES:
        for n in sorted(fsg.GM_TABLE3[t]):
            if t == "L" and n == 2:
                continue
            v, e, C = tail_classical_small(t, n)
            tails.append((ub(v), f"{t}{n}", e, C))
    for name in fsg.EXCEPTIONAL:
        v, e, C = tail_exceptional(name)
        tails.append((ub(v), name, e, C))
    tails.sort(key=lambda x: -x[0])
    for v, nm, e, C in tails[:6]:
        say(f"   {nm:6s} h({QMAX}) = {fmt(v)}   (m1 >= c q^{e}, C = {C})")
    say(f"   max over these families: {fmt(tails[0][0])} ({tails[0][1]});  min exponent e = {min(x[2] for x in tails)}, min C = {min(x[3] for x in tails)}")
    # derivative argument: d ln h / d ln q <= (1/2 + 1/(C ln 2) + 1)/ln q - e < 0
    cmin = min(x[3] for x in tails)
    emin = min(x[2] for x in tails)
    slope = (0.5 + 1 / (cmin * 0.6931) + 1) / mpmath.log(QMAX) - emin
    say(f"   monotonicity: d ln h / d ln q <= {float(slope):.3f} < 0 for q >= {QMAX}")
    vL2 = tail_L2()
    say(f"   L2(q), q > 2^20: h2(2^20) = {fmt(ub(vL2))}")
    vL2_4096 = tail_L2(QMAX)
    say(f"   (L2 tail bound at q = {QMAX} would be {fmt(ub(vL2_4096))})")
    tq = max(ub(tail_large_dim_q(n)) for n in range(13, NMAX + 1))
    say(f"   classical dim 13..{NMAX}, q > {QMAX} (Lemma 4.4): max T_n({QMAX}) = {fmt(tq)}")
    tn = ub(tail_large_dim_n(NMAX + 1))
    say(f"   classical dim > {NMAX}, all q (Lemma 4.4): U({NMAX + 1}) = {fmt(tn)}")
    nmin = 13
    while ub(tail_large_dim_n(nmin)) >= 1:
        nmin += 1
    say(f"   (U(n) < 1 from n = {nmin} on)")

    # --- variants for groups with product >= 0.3 ---------------------------------------------
    say("")
    say("variants (product with tau) for groups of dimension <= 12 and exceptional groups with product >= 0.3:")
    say("   name         GM (e^g+1)lnln | Robin B(x) | GM special ell | sigma(|S|)/|S| exact")
    near = [r for r in ROWS if r["prod_tau"] >= mpmath.mpf("0.3") and r["family"] in ("classical n<=12", "exceptional")]
    near.sort(key=lambda r: -r["prod_tau"])
    var_rows = []
    for r in near:
        v = variants_for(r)
        r2 = dict(name=r["name"], gm=r["prod_tau"], **v)
        var_rows.append(r2)
        gs = fmt(v.get("gm_special_ell", "-"))
        say(f"   {r['name']:12s} {fmt(r['prod_tau'], 6):>10s} | {fmt(v['robin'], 6):>10s} | {gs:>10s} | {float(v['sigma']):.6f}")

    # --- dimension >= 13 again, with the other choices GM's text allows ------------------------
    ROWS_SAVE = list(ROWS)
    FMAX_SAVE = dict(FAMILY_MAX)
    say("")
    say("dimension >= 13, variants (k for Lemma 4.3: 'GM4.3' = 3n/2 + 14 sqrt n + 12 + log2log2 q as GM state it;")
    say("   'L4.2' = 3n/2 + 4d(n) + pi(n) + log2log2 q + 3 log2 n + 8 from Lemma 4.2, plus 4 from Lemma 4.1(2)):")
    for Fv, Fname, krule in ((F_gm, "(e^g+1)lnln", "L4.2"), (F_robin, "Robin B", "GM4.3"), (F_robin, "Robin B", "L4.2")):
        del ROWS[:]
        FAMILY_MAX.clear()
        scan_classical_large(Fv, k_rule=krule)
        top = sorted(ROWS, key=lambda r: -r["prod_tau"])[:3]
        say(f"   per-subgroup factor {Fname}, k rule {krule}:  " +
            ";  ".join(f"{r['name']} (k={r['ell']}) {fmt(r['prod_tau'])}" for r in top))
    del ROWS[:]
    ROWS.extend(ROWS_SAVE)
    FAMILY_MAX.clear()
    FAMILY_MAX.update(FMAX_SAVE)

    # --- Robin variant over the whole dimension <= 12 / exceptional range: list exceptions ----
    say("")
    say("Robin variant (B(x) in place of (e^g+1) ln ln x), dimension <= 12 and exceptional, q <= 4096:")
    pp = fsg.prime_powers_upto(QMAX)
    rob_fail = []
    for t in fsg.CLASSICAL_TYPES:
        for n in sorted(fsg.GM_TABLE3[t]):
            if t == "L" and n == 2:
                continue
            for q, p, f in pp:
                if not fsg.classical_valid(t, n, q, p) or fsg.classical_order(t, n, q) <= ORDER_MIN:
                    continue
                order, m1, ell, b = classical_small_bound(t, n, q, p, f, F_robin)
                if ub(b) * tau(fsg.classical_out(t, n, q, p, f)) >= 1:
                    rob_fail.append(fsg.classical_name(t, n, q))
    for name, E in fsg.EXCEPTIONAL.items():
        for q, p, f in pp:
            if E["valid"](q, p, f) and fsg.exceptional_order(name, q) > ORDER_MIN:
                order, m1, ell, b = exc_bound(name, q, p, f, F_robin)
                if ub(b) * tau(E["out"](q, p, f)) >= 1:
                    rob_fail.append(f"{name}({q})")
    say(f"   {len(rob_fail)} fail: {', '.join(rob_fail)}")

    # --- write files ---------------------------------------------------------------------------
    keys = ["family", "name", "log10_order", "out", "tau_out", "ell", "m1", "bound", "prod_tau", "prod_max2tau",
            "type", "n", "q", "m2", "k44", "lemma", "has_tom"]
    with open(os.path.join(RES, "groups.csv"), "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=keys, extrasaction="ignore")
        w.writeheader()
        for r in sorted(ROWS, key=lambda r: -r["prod_tau"]):
            if r["prod_tau"] < mpmath.mpf("1e-3") and not r.get("keep_in_csv"):
                continue
            rr = {k: (fmt(v, 10) if not isinstance(v, (int, str, bool, float)) and v is not None else v) for k, v in r.items()}
            w.writerow(rr)
    with open(os.path.join(RES, "variants.csv"), "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["name", "gm_e_gamma_plus_1", "robin", "gm_special_ell", "sigma_exact", "sigma_decimal", "sigma_ratio"])
        for r in var_rows:
            w.writerow([r["name"], fmt(r["gm"], 10), fmt(r["robin"], 10), fmt(r.get("gm_special_ell", "")),
                        f"{r['sigma'].numerator}/{r['sigma'].denominator}", f"{float(r['sigma']):.10f}",
                        f"{float(r['sigma_ratio']):.6f}"])
    with open(os.path.join(RES, "small_groups.txt"), "w") as fh:
        fh.write("\n".join(small) + "\n")
    t_end = time.process_time()
    say("")
    say(f"CPU time: {t_end - t0:.1f} s")
    with open(os.path.join(RES, "summary.txt"), "w") as fh:
        fh.write("\n".join(log) + "\n")


if __name__ == "__main__":
    main()
