"""Gather the Table 3 check results into table3_check.csv.

Reads the result files copied from the cluster into ./results/:
  out_formula.txt   Out(S) from the standard description, need value
  outgap_<i>.txt    Out(S) from GAP's AutomorphismGroup (where it finished)
  bound_<i>.txt     upper bounds on J(S) - 1 (depth 0 and depth 1)
  exact_<i>.txt     exact J(S) - 1 (where computed)
Run from this folder:  python3 -I collect.py
"""
import csv
import glob
import os
from fractions import Fraction

here = os.path.dirname(os.path.abspath(__file__))
res = os.path.join(here, "results")


def lines(path, tag):
    if not os.path.exists(path):
        return []
    return [l.rstrip("\n").split("|") for l in open(path) if l.startswith(tag + "|")]


rows = {}
for f in lines(os.path.join(res, "out_formula.txt"), "OUT"):
    i = int(f[1])
    rows[i] = dict(index=i, S=f[2], out_order=int(f[3]), out=f[4],
                   max_ind_out=int(f[6]), need=Fraction(f[7]))

for i, r in rows.items():
    g = lines(os.path.join(res, "outgap_%d.txt" % i), "OUTGAP")
    if g:
        g = g[0]
        r["out_gap"] = "%s (order %s), max|Ind| %s" % (g[5], g[4], g[7])
        r["out_gap_agrees"] = (int(g[4]) == r["out_order"] and g[5] == r["out"]
                               and int(g[7]) == r["max_ind_out"])
    else:
        r["out_gap"] = "not finished"
        r["out_gap_agrees"] = ""

    b = os.path.join(res, "bound_%d.txt" % i)
    grp = lines(b, "GROUP")
    if grp:
        r["order"] = int(grp[0][3])
        r["n_max_classes"] = int(grp[0][4])
        r["maxes_source"] = grp[0][5]
    for f in lines(b, "BOUND"):
        d = int(f[1])
        r["bound_d%d" % d] = Fraction(f[3])
        r["sumbound_d%d" % d] = Fraction(f[5])
    mo = lines(b, "MAXORDERS")
    r["max_orders"] = mo[0][1] if mo else ""

    e = lines(os.path.join(res, "exact_%d.txt" % i), "EXACT")
    if e:
        r["exact"] = Fraction(e[0][5])
        r["n_indices"] = int(e[0][4])

out = os.path.join(here, "table3_check.csv")
cols = ["index", "S", "order", "out", "out_order", "max_ind_out", "need",
        "out_gap", "out_gap_agrees", "n_max_classes", "maxes_source",
        "exact", "exact_dec", "bound_d1", "bound_d1_dec", "bound_d0_dec",
        "sumbound_d1_dec", "best_dec", "best_times_maxind", "pass", "max_orders"]
with open(out, "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(cols)
    for i in sorted(rows):
        r = rows[i]
        cands = [r[k] for k in ("exact", "bound_d1", "bound_d0") if k in r]
        best = min(cands) if cands else None
        r["exact_dec"] = "%.5f" % r["exact"] if "exact" in r else ""
        r["bound_d1_dec"] = "%.5f" % r["bound_d1"] if "bound_d1" in r else ""
        r["bound_d0_dec"] = "%.5f" % r["bound_d0"] if "bound_d0" in r else ""
        r["sumbound_d1_dec"] = "%.5f" % r["sumbound_d1"] if "sumbound_d1" in r else ""
        r["best_dec"] = "%.5f" % best if best is not None else ""
        r["best_times_maxind"] = "%.4f" % (best * r["max_ind_out"]) if best is not None else ""
        r["pass"] = (best < r["need"]) if best is not None else ""
        w.writerow([str(r.get(c, "")) for c in cols])
print("wrote", out)
for i in sorted(rows):
    r = rows[i]
    print("%-7s Out %-8s need %-4s exact %-8s bound d1 %-8s d0 %-8s pass %s" % (
        r["S"], r["out"], r["need"], r["exact_dec"], r["bound_d1_dec"],
        r["bound_d0_dec"], r["pass"]))

# ---------------------------------------------------------------------------
# Markdown tables for README.md.  PAPER holds the entries of Table 3 of
# paper 1 (paper1.typ, label tab-exc), typed in only for the comparison
# column, after all numbers above were final.
PAPER = {
    "L3(8)": ("C6", "1/4", "0.0197 (exact)"), "L3(9)": ("C2^2", "1/3", "0.0269 (exact)"),
    "L3(11)": ("C2", "1/2", "0.0160 (exact)"), "L3(13)": ("S3", "1/4", "0.0300"),
    "L3(16)": ("order 24", "1/8", "0.0118"), "L4(4)": ("C2^2", "1/3", "0.0577"),
    "L4(5)": ("D8", "1/4", "0.0216"), "L5(3)": ("C2", "1/2", "0.0731"),
    "L5(4)": ("C2^2", "1/3", "0.0281"), "L6(2)": ("C2", "1/2", "0.145"),
    "L6(3)": ("C2^2", "1/3", "0.0242"), "L6(4)": ("D12", "1/6", "0.0075"),
    "L7(2)": ("C2", "1/2", "0.0358"), "L8(2)": ("C2", "1/2", "0.0349"),
    "O8+(2)": ("S3", "1/4", "0.0235 (exact)"), "O8+(3)": ("S4", "1/8", "0.0324"),
    "O8-(2)": ("C2", "1/2", "0.0234 (exact)"), "S8(2)": ("trivial", "1", "0.087"),
}
MAGMA = {"L3(13)", "L3(16)", "L4(4)", "L4(5)", "L5(3)", "L5(4)", "L6(3)", "L6(4)", "L8(2)"}


def check_of(r):
    if "agree with CTblLib" in r.get("maxes_source", ""):
        return "CTblLib"
    if r["S"] in MAGMA:
        return "Magma (../magma)"
    return "none"


def ours(r):
    if "exact" in r:
        return "%.5f exact (%s)" % (r["exact"], r["exact"])
    return "%.5f" % r["bound_d1"]


print("\nTABLE 18")
print("| S | Out(S) | need | ours | ratio | paper | maxes checked against |")
print("|---|---|---|---|---|---|---|")
for i in sorted(rows):
    r = rows[i]
    if r["S"] not in PAPER:
        continue
    print("| %s | %s | %s | %s | %s | %s | %s |" % (
        r["S"], r["out"], r["need"], ours(r), r["best_times_maxind"], PAPER[r["S"]][2],
        check_of(r)))
print("\nTABLE 5")
print("| S | order | Out(S) | our bound | maxes checked against |")
print("|---|---|---|---|---|")
for i in sorted(rows):
    r = rows[i]
    if r["S"] in PAPER:
        continue
    print("| %s | %.2e | %s | %.5f | %s |" % (r["S"], r["order"], r["out"], r["bound_d1"],
                                             check_of(r)))
