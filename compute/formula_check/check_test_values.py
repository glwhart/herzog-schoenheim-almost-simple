#!/usr/bin/env python3
"""Check the test values of Computation 2 against Theorem 3.1, from both programs' output.

Theorem 3.1 with N = S: G satisfies the conjecture if G/S does and the test value
    kappa(G/S) * (J(S) - 1)
is below 1, where kappa(G/S) is the number of subgroup indices of G/S and J(S) - 1 is the sum of 1/m
over the subgroup indices m > 1 of S.

For each of the two programs this script rebuilds the test value of every almost simple group from the
two ingredients that program wrote out (its kappa(G/S) and its J(S) - 1), without using any test value
the program printed, and then checks:
  1. program 1's printed test value (column `crude` of table.csv) equals kappa(G/S) * (J(S) - 1);
  2. the two programs give the same multiset of 251 exact test values;
  3. the test value is at least 1 for exactly the six groups of Computation 2, with the values the
     paper states, and the largest value below 1 is 23/30, for S7.
Standard library only. Run from the top of the repository:  python3 compute/formula_check/check_test_values.py
"""
import csv, os, sys
from fractions import Fraction

top = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
p = lambda *a: os.path.join(top, *a)
failures = []

def check(label, ok):
    print(('ok    ' if ok else 'FAIL  ') + label)
    if not ok:
        failures.append(label)

# ---- program 1: compute/simple/table.csv (one row per G; J is J(S), IndQ is kappa(G/S))
one = list(csv.DictReader(open(p('compute', 'simple', 'table.csv'))))
v1 = []
bad = []
for r in one:
    t = int(r['IndQ']) * (Fraction(r['J']) - 1)
    if t != Fraction(r['crude']):
        bad.append(r['G'])
    v1.append((t, r['S'], r['G']))
check(f"program 1: printed test value = kappa(G/S) * (J(S) - 1) for all {len(one)} groups", not bad)

# ---- program 2: check2_task1.csv gives J(S) - 1, check2_task2.csv gives Ind(G/S)
jm1 = {r['S']: Fraction(r['J_minus_1']) for r in csv.DictReader(open(p('compute', 'check2', 'simple', 'check2_task1.csv')))}
two = list(csv.DictReader(open(p('compute', 'check2', 'simple', 'check2_task2.csv'))))
v2 = [(len(r['IndQ'].split(',')) * jm1[r['S']], r['S'], r['G_mod_S']) for r in two]

check(f"both programs list 251 groups ({len(v1)} and {len(v2)})", len(v1) == len(v2) == 251)
check("the two multisets of exact test values are equal", sorted(t for t, *_ in v1) == sorted(t for t, *_ in v2))

# ---- the statement of Computation 2
stated = sorted([Fraction(43, 30), Fraction(22, 21)] + [Fraction(11, 10)] * 3 + [Fraction(33, 20)])
for name, v in (('program 1', v1), ('program 2', v2)):
    high = sorted(t for t, *_ in v if t >= 1)
    check(f"{name}: test value >= 1 for exactly six groups, 43/30, 22/21, 11/10 (three times), 33/20", high == stated)
    below = max((x for x in v if x[0] < 1), key=lambda x: x[0])
    check(f"{name}: largest test value below 1 is 23/30, for S7 (found {below[0]}, {below[1]} {below[2]})",
          below[0] == Fraction(23, 30) and below[1] in ('A7',))

print()
if failures:
    print(f"{len(failures)} check(s) failed")
    sys.exit(1)
print("all checks passed")
