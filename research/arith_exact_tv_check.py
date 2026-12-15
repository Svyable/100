"""Exact threshold TV formula checks; no floating point in assertions."""
from fractions import Fraction as F
from functools import lru_cache
from math import comb

@lru_cache(None)
def I(q,d):
    x=q**d-sum(j*I(q,j) for j in range(1,d) if d%j==0)
    assert x%d==0
    return x//d

def exact(q,r):
    s=q**r; i,j=I(q,r),I(q,2*r)
    n=j+i+comb(i,2)
    assert j>comb(i,2)
    # Three raw likelihood weights from the full GL mass law.
    rows=[(j,F(s*s,s*s-1)),(i,F(s,s-1)*F(s*s,s*s-1)),(comb(i,2),F(s,s-1)**2)]
    W=sum(c*w for c,w in rows)
    tv=sum(c*abs(w/W-F(1,n)) for c,w in rows)/2
    formula=F(j*i*i,n*((s-1)*n+i*i))
    assert tv==formula>0
    assert rows[0][1]<W/n<rows[1][1]<=rows[2][1]
    assert tv==F(j,n)-j*rows[0][1]/W
    # Rational t=2/q^floor(r/2) is a conservative upper bound for 2/sqrt(s).
    t=F(2,q**(r//2))
    if t<1:
        ratio=tv*s*F((r+1)**2,2*r)
        lo=(1-F(2,s))*(1-t)**2/(1+F(1,s))**2
        hi=1/((1-t)**2*(1-F(1,s)))
        assert lo<=ratio<=hi
    return tv

if __name__=='__main__':
    qs=(2,3,4,5,7,8,9,11,16,25,31,49,64,101)
    count=0
    for q in qs:
        for r in range(2,41):
            exact(q,r); count+=1
    assert exact(2,2)==F(3,52)
    assert exact(2,2)!=0
    # Mutation: omit repeated-factor class, which changes the original binary case.
    assert I(2,2)==1 and comb(I(2,2),2)==0
    print('exact threshold cases:',count)
    for q,r in [(2,2),(3,2),(2,3),(2,4),(2,8),(2,16),(3,16)]:
        v=exact(q,r)
        print(q,r,str(v) if r<=4 else '-',float(v),float(r*q**r*v))
