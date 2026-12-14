"""Compare our second computation (check2_task1.csv, check2_task2.csv, written
by collect.py) with the first one (hs/compute/simple/table.csv and
table_sporadic.csv).

    python3 compare.py PATH/TO/hs/compute/simple

Groups S are paired by order (by name for the two groups of order 20160).
Groups G are paired within each S by (order of G, structure of G/S); where
several G share these, the values are compared as multisets.  The first
table gives the sharp value only where its crude bound
crude = |Ind(G/S)| * (J(S) - 1) is at least 1; everywhere else we check that
our T(G) is at most that crude bound and below 1.
"""
import csv
import sys
from collections import defaultdict
from fractions import Fraction

ref = sys.argv[1] if len(sys.argv) > 1 else "../../simple"
mine1 = list(csv.DictReader(open("check2_task1.csv")))
mine2 = list(csv.DictReader(open("check2_task2.csv")))
tab = list(csv.DictReader(open(f"{ref}/table.csv")))
spor = list(csv.DictReader(open(f"{ref}/table_sporadic.csv")))

agree, disagree = 0, []


def check(what, a, b):
    global agree
    if a == b:
        agree += 1
    else:
        disagree.append((what, a, b))


def pair_S(order, name, names_by_order):
    cands = names_by_order[order]
    if len(cands) == 1:
        return cands[0]
    # order 20160: A8 and L3(4)
    return {"A8": "A8", "L3(4)": "PSL(3,4)"}[name]


# --- Task 1: J(S) and number of indices ---------------------------------------
tabS = {}
for r in tab:
    tabS[r["S"]] = (int(r["order_S"]), Fraction(r["J"]), int(r["Out"]))
names_by_order = defaultdict(list)
for s, (o, _, _) in tabS.items():
    names_by_order[o].append(s)
sporS = {r["S"]: r for r in spor}

name_of = {}          # our name -> their name
for r in mine1:
    o, J = int(r["order_S"]), Fraction(r["J"])
    if int(r["index"]) <= 97:
        theirs = pair_S(o, r["S"], names_by_order)
        name_of[r["S"]] = theirs
        check(f"J({r['S']} = {theirs})", J, tabS[theirs][1])
    if r["S"] in sporS:
        q = sporS[r["S"]]
        check(f"order({r['S']})", o, int(q["order_S"]))
        check(f"J({r['S']}) in table_sporadic", J, Fraction(q["J"]))
        check(f"number of indices of {r['S']}", int(r["n_indices"]), int(q["nInd"]))
n_task1 = agree
print(f"Task 1: {len(mine1)} groups; {agree} values agree")

# --- Task 2 --------------------------------------------------------------------
JS = {r["S"]: Fraction(r["J_minus_1"]) for r in mine1}
ours = defaultdict(list)     # (their S, order_G, G/S) -> list of rows
for r in mine2:
    s = name_of[r["S"]]
    ours[(s, int(r["order_G"]), r["G_mod_S"])].append(r)
theirs = defaultdict(list)
for r in tab:
    g = r["G"]
    gs = g[g.index("[") + 1:g.rindex("]")] if "[" in g else "1"
    theirs[(r["S"], int(r["order_G"]), gs)].append(r)

check("number of groups G", len(mine2), len(tab))
check("set of (S, |G|, G/S) buckets", sorted(ours), sorted(theirs))
# |Out(S)|: the largest G is Aut(S)
for s, (o, J, out) in tabS.items():
    mx = max(int(r["order_G"]) for r in mine2 if name_of[r["S"]] == s) // o
    check(f"|Out({s})|", mx, out)

sharp_rows = []
for key in sorted(set(ours) | set(theirs)):
    a, b = ours.get(key, []), theirs.get(key, [])
    check(f"number of G in {key}", len(a), len(b))
    if not a or not b:
        continue
    check(f"|Ind(G/S)| for {key}", sorted(len(r["IndQ"].split(",")) for r in a),
          sorted(int(r["IndQ"]) for r in b))
    crude_ours = sorted(len(r["IndQ"].split(",")) * JS[r["S"]] for r in a)
    check(f"crude bound for {key}", crude_ours, sorted(Fraction(r["crude"]) for r in b))
    # sharp value, where they give it
    sharp_b = sorted(float(r["sharp"]) for r in b if r["sharp"] != "-")
    if sharp_b:
        sharp_a = sorted(float(Fraction(r["T"])) for r in a)
        same = len(sharp_a) == len(sharp_b) and all(
            abs(x - y) < 1e-12 for x, y in zip(sharp_a, sharp_b))
        check(f"sharp value for {key}: ours {sharp_a}, theirs {sharp_b}", True, same)
        sharp_rows.append((key, sorted(r["T"] for r in a), sharp_b))
    # status
    def st(r):
        crude = len(r["IndQ"].split(",")) * JS[r["S"]]
        T = Fraction(r["T"])
        if crude < 1:
            return "COVERED"
        return "COVERED(sharp)" if T < 1 else "NOT"
    check(f"status for {key}", sorted(st(r) for r in a), sorted(r["status"] for r in b))
    for r in a:
        T = Fraction(r["T"])
        crude = len(r["IndQ"].split(",")) * JS[r["S"]]
        if not T <= crude:
            disagree.append((f"our T exceeds the crude bound for {key}", T, crude))

print(f"Task 2: {len(mine2)} groups G; {agree - n_task1} comparisons agree")
print("rows where the first table gives a sharp value (ours exact, theirs decimal):")
for x in sharp_rows:
    print("  ", x)
print(f"disagreements: {len(disagree)}")
for d in disagree:
    print("  ", d)
print("T(G) >= 1 in our computation:",
      [(name_of[r["S"]], r["order_G"], r["G_mod_S"], r["T"]) for r in mine2
       if Fraction(r["T"]) >= 1])
