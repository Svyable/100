from fractions import Fraction as F
from functools import lru_cache
from math import comb, log

@lru_cache(None)
def I(q,d):
    return (q**d-sum(j*I(q,j) for j in range(1,d) if d%j==0))//d

def near(q,r,l):
    n=2*r+l
    assert 0<=l<r
    J=I(q,n)
    rows=[(J,F(1))]
    for d in range(r,n//2+1):
        e=n-d;s=q**d;t=q**e
        if d==e:
            rows.extend([(I(q,d),F(s,s-1)),(comb(I(q,d),2),F(s+1,s-1))])
        else:
            rows.append((I(q,d)*I(q,e),F(s*t-1,(s-1)*(t-1))))
    N=sum(c for c,w in rows); W=sum(c*w for c,w in rows)
    tv=sum(c*abs(w/W-F(1,N)) for c,w in rows)/2
    if all(w>W/N for c,w in rows[1:] if c):
        assert tv==F(J,N)-F(J,1)/W
    return tv

def loss(q,r,l):
    return F(1,q**(l+1))+F(5*l+4,2*r)

def test():
    count=0
    for q in (2,3,4,5,11):
        for r in (8,16,32):
            vals=[near(q,r,l) for l in range(r)]
            count+=len(vals)
            best=max(vals); l=vals.index(best)
            pred=min(range(r),key=lambda k:loss(q,r,k))
            rescaled=best*r*q**r*F(q-1,2*q)
            # Exact identities only; asymptotic predictions are illustrations, not finite universal assertions.
            assert 0<rescaled<1
            print(q,r,l,pred,round(float(rescaled),8),round(float(r*(1-rescaled))-2.5*log(r,q),6),flush=True)
    assert near(2,2,0)==F(3,52) and near(2,2,1)==F(15,188)
    print('exact near-threshold profiles:',count)
if __name__=='__main__': test()
