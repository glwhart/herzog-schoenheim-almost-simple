"""Collect our second computation into two CSV files and run the internal
checks.  Run in a folder holding copies of the cluster folders results/ and
results_fm/ (see README.md):

    python3 collect.py

Writes check2_task1.csv (one row per simple group) and check2_task2.csv (one
row per almost simple group G).  Task 2 has two routes: the full lattice of S
(results/task2_N.txt) and the subgroups of S taken from its maximal subgroups
(results_fm/task2_N.txt).  The lattice route is used where it finished; the
two are compared where both finished.
"""
import csv
from collections import Counter
from fractions import Fraction
from parse import records

P1 = ["results/task2_[0-9].txt", "results/task2_[0-9][0-9].txt"]
FM = ["results_fm/task2_[0-9].txt", "results_fm/task2_[0-9][0-9].txt"]
RERUN = ["results/task2_*_pass1_rerun.txt"]


def recs(tag, pats):
    out = []
    for pat in pats:
        out += records(pat, tag)
    return out


def task2_route(pats):
    """{S index: list of G rows}, only for S whose run wrote DONE."""
    done = {int(p[1]): int(p[2]) for p in recs("DONE", pats)}
    indg = {(int(p[1]), int(p[2])): p[3] for p in recs("INDG", pats)}
    lat = {int(p[1]): p for p in recs("LATTICE", pats)}
    rows = {}
    for p in recs("TASK2", pats):
        i, k = int(p[1]), int(p[4])
        if i not in done:
            continue
        rows.setdefault(i, []).append(dict(
            index=i, S=p[2], order_S=int(p[3]), k=k, order_G=int(p[5]),
            G_mod_S=p[6], IndQ=p[7], outside=p[8], n_orders_G=int(p[9]),
            T=Fraction(p[10]), Ind_G=indg[(i, k)]))
    for i in rows:
        if len(rows[i]) != done[i]:
            raise SystemExit(f"S index {i}: {len(rows[i])} rows, DONE says {done[i]}")
    return rows, lat


def key(r):
    # invariants of G that we use to pair groups between runs
    return (r["order_G"], r["G_mod_S"], r["outside"])


t1 = {int(p[1]): p for p in records("results/task1_*.txt", "TASK1")}
latrows, lat = task2_route(P1)
fmrows, fmlat = task2_route(FM)

# --- internal checks -------------------------------------------------------
print("Task 1 groups:", len(t1))
ok = sum(1 for i in lat if lat[i][6] == t1[i][6])
print(f"Ind(S): task 1 (maxes) vs full lattice: {ok} of {len(lat)} agree")
bad = [i for i in lat if lat[i][6] != t1[i][6]]
if bad:
    print("   disagree:", bad)
ok = sum(1 for i in fmlat if fmlat[i][6] == t1[i][6])
print(f"Ind(S): task 1 vs subgroups of maxes (task2fm): {ok} of {len(fmlat)} agree")

both = sorted(set(latrows) & set(fmrows))
nG = same = 0
for i in both:
    a = sorted((key(r), r["T"], r["Ind_G"]) for r in latrows[i])
    b = sorted((key(r), r["T"], r["Ind_G"]) for r in fmrows[i])
    nG += len(a)
    if a == b:
        same += len(a)
    else:
        print("   lattice route and maxes route differ for S index", i)
print(f"T(G) and Ind(G): lattice route vs maxes route: {len(both)} S, "
      f"{same} of {nG} groups G identical")

checks = recs("EXTCHECK", ["results/task2check_*.txt"])
print("OrdersViaNormal vs GAP ExtendSubgroupsOfNormal:",
      dict(Counter(c[4] for c in checks)))
# the check jobs repeat pass 1 from scratch; pair groups by invariants
rerun = {}
for p in recs("TASK2", RERUN):
    rerun.setdefault(int(p[1]), []).append(((int(p[5]), p[6], p[8]), Fraction(p[10])))
rs = [i for i in rerun if i in latrows]
rr = sum(1 for i in rs if sorted(rerun[i]) == sorted((key(r), r["T"]) for r in latrows[i]))
print(f"pass 1 repeated from scratch in the check jobs: {rr} of {len(rs)} S identical")

# --- final tables -------------------------------------------------------------
final = {}
route = {}
for i in range(1, 98):
    if i in latrows:
        final[i], route[i] = latrows[i], "lattice"
    elif i in fmrows:
        final[i], route[i] = fmrows[i], "maxes"
missing = [i for i in range(1, 98) if i not in final]
print("S without task 2 results:", missing)

with open("check2_task1.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["index", "S", "order_S", "n_indices", "J_minus_1", "J", "Ind_S",
                "lattice_agrees", "source_of_maxes", "ms"])
    for i in sorted(t1):
        p = t1[i]
        agree = str(lat[i][6] == p[6]) if i in lat else ""
        w.writerow([i, p[2], p[3], p[4], p[5], str(Fraction(p[5]) + 1), p[6],
                    agree, p[7], p[8]])

with open("check2_task2.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["index", "S", "order_S", "k", "order_G", "G_mod_S", "IndQ",
                "orders_outside_S", "n_orders_G", "T", "T_ge_1", "route", "Ind_G"])
    for i in sorted(final):
        for r in sorted(final[i], key=lambda r: (r["order_G"], r["k"])):
            w.writerow([i, r["S"], r["order_S"], r["k"], r["order_G"], r["G_mod_S"],
                        r["IndQ"], r["outside"], r["n_orders_G"], r["T"],
                        r["T"] >= 1, route[i], r["Ind_G"]])

allG = [r for i in final for r in final[i]]
print("groups G:", len(allG), "over", len(final), "simple groups")
print("T(G) >= 1:", [(r["S"], r["order_G"], r["G_mod_S"], str(r["T"]))
                     for r in allG if r["T"] >= 1])
