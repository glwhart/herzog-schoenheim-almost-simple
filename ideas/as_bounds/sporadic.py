"""Sporadic groups (and the Tits group) with Out = C2 that are not in compute/simple/table.md.
Bound: GM Corollary 2.5 with B1, J(S) - 1 <= (ell/m1)(e^g + 1) ln ln(|S|/m1),
data from GM Table 1 (ATLAS): order, smallest index m1 of a maximal subgroup, ell >= number of
isomorphism types of maximal subgroups. Need J(S) - 1 < 1/2 (|Ind(C2)| = 2)."""
from common import B_gm
DATA = [  # name, order, m1, ell (GM Table 1)
    ('He', 4030387200, 2058, 10),
    ('Suz', 448345497600, 1782, 16),
    ("O'N", 460815505920, 122760, 9),
    ('Fi22', 64561751654400, 3510, 13),
    ('HN', 273030912000000, 114000, 14),
    ("Fi24'", 1255205709190661721292800, 306936, 22),
    ('2F4(2)\'', 17971200, 1600, 6),
]
for name, n, m1, ell in DATA:
    b = ell / m1 * B_gm(-(-n // m1))
    print(f"{name:8s} |S|={n:.3e} m1={m1:7d} ell<={ell:2d}  J(S)-1 <= {b:.4f}   2*bound = {2*b:.4f}  {'OK' if 2*b < 1 else 'FAIL'}")
