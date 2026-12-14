# Independent check of Section 5.7 (Lemma 5.7, Proposition 5.8, Table 4) of paper_split/almost_simple.typ.
# Written without reading maxsub.py. Run: python3 independent_check.py (standard library only).
import csv, re, os
from fractions import Fraction as F
from math import log, sqrt, log2, gcd
def isprime(n): return n>1 and all(n%k for k in range(2,int(n**.5)+1))
def pp(q):
    for p in range(2,q+1):
        if q%p==0:
            f=0;m=q
            while m%p==0: m//=p;f+=1
            return (p,f) if m==1 else None
def divs(n): return [k for k in range(1,n+1) if n%k==0]
def tau(n): return len(divs(n))
def A(q):
    p,f=pp(q); e=0 if f==1 else 1
    return 2*(1+log(q))/(q+1)+6*(1+log(q+1))/(q*q-1)+512/(q*(q*q-1))+e*2*(1+1.5*log(q))*(sqrt(q)+log2(log2(q)))/(q*q-1)
def A1(q):  # epsilon=1 always
    return 2*(1+log(q))/(q+1)+6*(1+log(q+1))/(q*q-1)+512/(q*(q*q-1))+2*(1+1.5*log(q))*(sqrt(q)+log2(log2(q)))/(q*q-1)
# exact J-1 from GAP table
exact={}
for r in csv.DictReader(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'compute', 'simple', 'table.csv'))):
    exact[r['S']]=F(r['J'])-1
def name(q):
    if q in (4,5): return 'A5'
    if q==9: return 'A6'
    if q==7:
        for k in ('PSL(3,2)','PSL(2,7)','L3(2)'):
            if k in exact: return k
    return f'PSL(2,{q})'
qs=[q for q in range(4,272) if pp(q)]
bad=[]
for q in qs:
    n=name(q)
    if n not in exact: print('missing',q,n); continue
    if A(q) < float(exact[n]): bad.append(q)
print('A(q) < exact for q in', bad, '(only matters if q >= 23)')
Q0=128  # Proposition 7.9: one inequality from q = 128 on (it started at q = 99 until 12 Dec 2026)
print('product at', Q0, ':', 2*sqrt(2*log2(Q0))*A1(Q0))
# monotone check of 2 sqrt(2 log2 q) A1(q) over q>=Q0, on a fine log grid
import math
prev=None; worst=0
x=float(Q0)
while x<1e15:
    v=2*sqrt(2*log2(x))*A1(x)
    if prev is not None and v>prev+1e-15: print('not decreasing at',x); break
    prev=v; x*=1.001
print('decreasing on grid to 1e15; last', prev)
mid=[q for q in qs if 23<=q<Q0 and q not in (25,27)]
vals={q:tau(gcd(2,q-1)*pp(q)[1])*A(q) for q in mid}
print(len(mid),'middle q; max', max(vals.values()), 'at', max(vals,key=vals.get))
# small q: divisor sums from listed maximal orders
tab={4:[12,10,6],5:[12,10,6],7:[24,21],8:[56,18,14],9:[60,36,24],11:[60,55,12],13:[78,14,12],16:[240,60,34,30],
     17:[136,24,18,16],19:[171,60,20,18],25:[300,120,26,24],27:[351,28,26,12]}
for q,M in tab.items():
    d=gcd(2,q-1); S=q*(q*q-1)//d
    O=set()
    for m in M: O.update([1,2,3,4,5,6,10,12,60] if (q in (9,11,19) and m==60) else divs(m))
    b=sum(F(o,S) for o in O if o<S)
    t=tau(d*pp(q)[1])
    print(q,S,b,'exact' if b==exact[name(q)] else f'(exact {exact[name(q)]})', t, round(float(t*b),3))
