from fractions import Fraction as F
from functools import lru_cache
from math import comb, isqrt

@lru_cache(None)
def I(q,d):
    proper = sum(j*I(q,j) for j in range(1,d//2+1) if d%j==0)
    assert (q**d-proper)%d==0
    return (q**d-proper)//d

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
    return sum(c*abs(w/W-F(1,N)) for c,w in rows)/2

def threshold(r): return (10*r+9)//25

def rational_cut(r):
    a=(2*r+1)*(r+1)**3
    return F(a,2*(r*r+3*r+1)**2-a)

def primepowers(N):
    vals=set()
    for p in range(2,N+1):
        if any(p%d==0 for d in range(2,isqrt(p)+1)): continue
        x=p
        while x<=N:
            vals.add(x);x*=p
    return sorted(vals)

def main():
    assert near(2,2,0)==F(3,52) and near(2,2,1)==F(15,188)
    qs=primepowers(100)
    pair_count=0; mismatch=[]; band_count=0; band_mismatch=[]
    for r in range(2,81):
        for q in qs:
            if q not in (2,3,4,5) and abs(q-threshold(r))>5: continue
            a,b=near(q,r,0),near(q,r,1)
            pair_count+=1
            if (a>b)!=(q>threshold(r)):
                mismatch.append((r,q,'2r' if a>b else '2r+1' if b>a else 'tie'))
    for r in (8,12,16,20,24,32):
        for q in qs:
            if not (F(r,4)<=q<=r and abs(q-threshold(r))<=3): continue
            vals=[near(q,r,l) for l in range(r)]
            band_count+=len(vals)
            if max(vals)>max(vals[:2]): band_mismatch.append((r,q,vals.index(max(vals))))
    assert all(r<20 for r,q,_ in mismatch),mismatch
    assert all(r<20 for r,q,_ in band_mismatch),band_mismatch
    for r in range(20,10001): assert rational_cut(r).__floor__()==threshold(r)
    print('pair comparisons:',pair_count,'finite exceptions:',mismatch)
    print('near-band profiles:',band_count,'localization exceptions:',band_mismatch)
    print('rational cutoff floor checks: 9981')
if __name__=='__main__':main()
