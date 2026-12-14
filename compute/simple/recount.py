"""Independent recount of the nonabelian simple groups of order at most 10^7, from the order formulas
of the classification (alternating, classical, exceptional, sporadic), with the standard small
isomorphisms removed. Compares the list with GAP's AllSmallNonabelianSimpleGroups([1..10^7]) as
recorded in table.csv and table_sporadic.csv.  Usage: python3 recount.py"""
import csv, math, collections
B = 10**7
def pp(limit):  # prime powers q >= 2 up to limit, as (q, p, f)
    out = []
    for p in range(2, limit + 1):
        if all(p % r for r in range(2, int(p**.5) + 1)):
            q, f = p, 1
            while q <= limit: out.append((q, p, f)); q *= p; f += 1
    return sorted(out)
Q = pp(400)
G = {}
def add(name, order):
    if order <= B: G[name] = order
for n in range(5, 13): add(f"A{n}", math.factorial(n) // 2)
for n in range(2, 8):
    for q, p, f in Q:
        o = q**(n*(n-1)//2); 
        for i in range(2, n+1): o *= q**i - 1
        o //= math.gcd(n, q - 1)
        if (n, q) not in [(2, 2), (2, 3)]: add(f"L{n}({q})", o)
for n in range(3, 8):
    for q, p, f in Q:
        o = q**(n*(n-1)//2)
        for i in range(2, n+1): o *= q**i - (-1)**i
        o //= math.gcd(n, q + 1)
        if (n, q) != (3, 2): add(f"U{n}({q})", o)
for m in range(2, 6):
    for q, p, f in Q:
        o = q**(m*m)
        for i in range(1, m+1): o *= q**(2*i) - 1
        o //= math.gcd(2, q - 1)
        if (m, q) != (2, 2): add(f"S{2*m}({q})", o)
        if m >= 3 and q % 2: add(f"O{2*m+1}({q})", o)
for m in range(4, 6):
    for q, p, f in Q:
        base = q**(m*(m-1))
        for i in range(1, m): base *= q**(2*i) - 1
        add(f"O+{2*m}({q})", base * (q**m - 1) // math.gcd(4, q**m - 1))
        add(f"O-{2*m}({q})", base * (q**m + 1) // math.gcd(4, q**m + 1))
for q, p, f in Q:
    if q >= 3: add(f"G2({q})", q**6 * (q**6 - 1) * (q**2 - 1))
    if p == 2 and f % 2 and q >= 8: add(f"Sz({q})", q**2 * (q**2 + 1) * (q - 1))
    if p == 3 and f % 2 and q >= 27: add(f"2G2({q})", q**3 * (q**3 + 1) * (q - 1))
    add(f"3D4({q})", q**12 * (q**8 + q**4 + 1) * (q**6 - 1) * (q**2 - 1))
add("2F4(2)'", 17971200)
for nm, o in [("M11", 7920), ("M12", 95040), ("J1", 175560), ("M22", 443520), ("J2", 604800),
              ("M23", 10200960), ("HS", 44352000), ("J3", 50232960)]: add(nm, o)
# standard isomorphisms between the names above: drop the second name of each pair
for dup in ["L2(4)", "L2(5)", "L2(9)", "L3(2)", "L4(2)", "S4(3)"]:   # A5, A5, A6, L2(7), A8, U4(2)
    G.pop(dup, None)
mine = collections.Counter(G.values())
# GAP's list, one row per simple group S (table.csv repeats S once per G)
gap = {}
for f in ["table.csv", "table_sporadic.csv"]:
    for r in csv.DictReader(open(f)):
        if int(r["order_S"]) <= B: gap[r["S"]] = int(r["order_S"])
theirs = collections.Counter(gap.values())
print("recount:", len(G), "groups;  GAP list (order <= 10^7):", len(gap), "groups")
bad = [(o, mine[o], theirs[o]) for o in sorted(set(mine) | set(theirs)) if mine[o] != theirs[o]]
print("orders where the counts differ:", bad or "none")
for o in sorted(mine):
    if mine[o] > 1: print("two groups of order", o, sorted(k for k, v in G.items() if v == o))
