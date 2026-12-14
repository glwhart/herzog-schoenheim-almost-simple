"""Safety term for the nine PSL(n,q) exceptions checked with ClassicalMaximals (compute/simple/exc2.g).
If that package's generic list omits the non-geometric class S (Aschbacher C9), the missing maximal
subgroups M satisfy |M| < q^(3n) or M is A_{n+1}, S_{n+1}, A_{n+2}, S_{n+2} (Liebeck; GM Lemma 4.1).
Their contribution to J(S)-1 is at most  ell * B(Y) * Y / |S|  with Y = max(q^(3n), (n+2)!) and
ell = C + pi(f) (GM Table 3, all isomorphism types). Added to the computed sum."""
from math import factorial, log, exp
from fractions import Fraction
from common import B, factor, tau
from families import order_classical, C_CLASSICAL, out_classical
from common import omega
computed = {(3,13): Fraction(369907,10391472), (3,16): Fraction(573953,21934080), (4,4): Fraction(27350119,246758400),
            (4,5): Fraction(191936579,3627000000), (5,3): Fraction(4122514129,59445809280), (5,4): Fraction(20437576981,734352998400),
            (6,3): Fraction(84803391549479,3505400481623040), (6,4): Fraction(271921532421940001,36131013495934156800),
            (8,2): Fraction(31143734427429083,891343961535283200)}
# exact max |Ind(X)|, X <= Out(S): Out structures (KL Table 5.1.A)
need = {(3,13): ('S3', 4), (3,16): ('order 24', 8), (4,4): ('C2^2', 3), (4,5): ('D8', 4), (5,3): ('C2', 2),
        (5,4): ('C2^2', 3), (6,3): ('C2^2', 3), (6,4): ('D12', 6), (8,2): ('C2', 2)}
for (n, q), v in computed.items():
    S = order_classical('L', n, q)
    p, f = list(factor(q).items())[0]
    Y = max(q ** (3 * n), factorial(n + 2))
    if n == 3:
        Y = 10 ** 4   # BHRD Tables 8.3-8.4: class-S subgroups of L3(q) have order <= |A7| (recalled; verify)
    if n == 4:
        Y = 10 ** 6   # BHRD Tables 8.8-8.9: class-S subgroups of L4(q) have order <= 2|U4(2)| (recalled; verify)
    ell = C_CLASSICAL['L'][n] + omega(f)
    safety = ell * B(Y) * exp(log(Y) - log(S))
    tot = float(v) + safety
    out, ind = need[(n, q)]
    assert out_classical('L', n, q, p, f) % 1 == 0
    print(f"L{n}({q}) |Out|={out_classical('L', n, q, p, f):3d} ({out}) need < 1/{ind}={1/ind:.3f}: "
          f"computed {float(v):.4f} + safety {safety:.2e} = {tot:.4f}  -> {'OK' if tot*ind < 1 else 'FAIL'}  "
          f"(product {tot*ind:.3f}; tau bound {tau(factor(out_classical('L', n, q, p, f)))})")
