from fractions import Fraction as F
from functools import lru_cache
from math import comb
@lru_cache(None)
def I(q,d):
    return (q**d-sum(j*I(q,j) for j in range(1,d) if d%j==0))//d

def near(q,r,l):
    assert 0<=l<r
    n=2*r+l
    rows=[(I(q,n),F(1))]
    for d in range(r,n//2+1):
        e=n-d;s=q**d;t=q**e
        if d==e:
            rows.extend([(I(q,d),F(s,s-1)),(comb(I(q,d),2),F(s+1,s-1))])
        else:
            rows.append((I(q,d)*I(q,e),F(s*t-1,(s-1)*(t-1))))
    N=sum(c for c,w in rows); W=sum(c*w for c,w in rows)
    tv=sum(c*abs(w/W-F(1,N)) for c,w in rows)/2
    delta=W/N-1
    assert F(rows[0][0],N)*delta/(1+delta)<=tv<=delta/(1+delta)
    return tv

if __name__=='__main__':
    assert near(2,2,0)==F(3,52)
    assert near(2,2,1)==F(15,188)>near(2,2,0)
    count=0
    for q in (2,3,4,5,7,8,9,16,31,101):
        for r in range(2,41):
            for l in range(min(r,7)):
                tv=near(q,r,l)
                assert tv>0
                if r>=14: assert r*q**r*tv<=60
                count+=1
    print('exact near-threshold cases:',count)
    for q in (2,3,5):
        for r in (8,16,32,64,128):
            l=(r-1).bit_length()
            print(q,r,l,float(r*q**r*near(q,r,l)),float(F(2*q,q-1)))
