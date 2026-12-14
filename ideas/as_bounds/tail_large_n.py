"""Tail for classical groups of dimension n >= 13 outside pass2_large_n.py's box
(n > 64 with any q, or 13 <= n <= 64 with q > 1024). Majorant of (J(S)-1)*tau(|Out S|):
  term1 <= k * B(q^(n^2)) / m1,   k = 1.5n + 14 sqrt(n) + 12 + log2 log2 q,
           m1 >= q^(n-2) (q^(2n-4) unitary; GM Table 2),
  term2 <= h * B(X) X / |S|,  X = q^(3 delta n), h = 2 n^5.2 + n log2 log2 q >= number of classes of
           maximal subgroups (Hasa, as used in GM Lemma 4.4),
           |S| >= q^(n(n-2)/2) / 4  (q^(n^2-n)/3 unitary)  (GM Table 2, weakest row),
  tau(|Out|) <= 2 sqrt(|Out|) <= 2 sqrt(8 n log2 q)   (|Out| <= 2 d f g with d <= max(n,4), g <= 2 for n >= 13).
All in logs. Prints the largest value found on the grid."""
from math import log, log2, sqrt
EG = 1.7811
def lB(lx):  # log of Robin B(x) given ln x
    ll = log(lx)
    return log(EG * ll + 0.6483 / ll)
worst = (-1e9, None)
qs_small = [2, 3, 4, 5, 7, 8, 9, 16, 32, 64, 128, 256, 512, 1024, 1025]
for n in range(13, 1001):
    qs = [1025, 2 ** 11, 2 ** 20, 2 ** 64, 10 ** 100] if n <= 64 else qs_small + [2 ** 20, 10 ** 100]
    for uni in (False, True):
        for q in qs:
            lq = log(q)
            k = 1.5 * n + 14 * sqrt(n) + 12 + log2(log2(q))
            a = (2 * n - 4) if uni else (n - 2)
            t1 = log(k) + lB(n * n * lq) - a * lq
            delta = 2 if uni else 1
            lX = 3 * delta * n * lq
            lS = (n * n - n) * lq - log(3) if uni else (n * (n - 2) / 2) * lq - log(4)
            t2 = log(2 * n ** 5.2 + n * log2(log2(q))) + lB(lX) + lX - lS
            from math import exp
            mx = max(t1, t2)
            tot = mx + log(exp(t1 - mx) + exp(t2 - mx)) + log(2 * sqrt(8 * n * log2(q)))
            if tot > worst[0]:
                worst = (tot, (n, q, uni))
print('largest log10 majorant on grid:', worst[0] / log(10), 'at', worst[1])
