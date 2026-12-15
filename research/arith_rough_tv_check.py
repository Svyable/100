"""Exact factor-profile census for the rough conditional TV candidate."""
from fractions import Fraction as F
from math import comb, factorial, prod
from collections import Counter
from functools import lru_cache

@lru_cache(None)
def irreducibles(q,d):
    return (q**d-sum(j*irreducibles(q,j) for j in range(1,d) if d%j==0))//d

@lru_cache(None)
def partitions(n,lo=1):
    if n==0: return ((),)
    return tuple((a,)+tail for a in range(lo,n+1) for tail in partitions(n-a,a))

def profiles(q,n,r,d=None):
    if d is None: d=r
    if n==0:
        yield 1,F(1),0
        return
    if d>n: return
    I=irreducibles(q,d)
    for s in range(n//d+1):
        for p in partitions(s):
            k=len(p)
            if k>I: continue
            count=comb(I,k)*factorial(k)//prod(factorial(v) for v in Counter(p).values())
            w=prod((F(q**(d*j),q**(d*j)-1) for m in p for j in range(1,m+1)),start=F(1))
            for c,v,a in profiles(q,n-d*s,r,d+1):
                yield count*c,w*v,(k if d==r else a)

def exact(q,n,r):
    rows=list(profiles(q,n,r))
    N=sum(c for c,w,a in rows); W=sum(c*w for c,w,a in rows)
    assert N>0
    tv=sum(c*abs(w/W-F(1,N)) for c,w,a in rows)/2
    mean=F(sum(c*a for c,w,a in rows),N)
    coeff=sum(c*abs(a-mean) for c,w,a in rows)/(2*N)
    # Exact remainder bound from divisor convolution, divided by 2 for TV cancels centering factor.
    # w=1+a/(q^r-1)+R, E R <= q^(-r-1)/(1-1/q)/Pr(E).
    pE=F(N,q**n); m=W/N
    err=F(1,q**(r+1))*F(q,q-1)/pE/m
    assert abs(tv-coeff/(q**r-1)/m)<=err
    if n<2*r: assert tv==0
    return tv, coeff, N

@lru_cache(None)
def rough_perm(n,r):
    if n==0: return F(1)
    return sum((rough_perm(n-j,r) for j in range(r,n+1)), F(0))/n

def perm_coeff(n,r):
    p=rough_perm(n,r)
    mu=rough_perm(n-r,r)/r/p
    # Probability of no r-cycles and no shorter cycles, divided by p.
    zero=rough_perm(n,r+1)/p
    assert 0<=mu<=1
    return mu*zero

if __name__=='__main__':
    count=0; maxerr=F(0)
    for r in range(2,5):
        for n in range(r,19):
            for q in (2,3,5,11,31,101):
                tv,coef,N=exact(q,n,r); c=perm_coeff(n,r)
                maxerr=max(maxerr,q*abs(q**r*tv-c)); count+=1
    print('exact profile cases:',count)
    print('max observed q*abs(q^r TV-C):',float(maxerr))
    for r,n in [(2,4),(2,8),(2,16),(3,9),(4,16)]:
        print('r,n=',r,n,'C=',perm_coeff(n,r),'scaled TV=',*[round(float(q**r*exact(q,n,r)[0]),8) for q in (5,31,101)])
    assert exact(2,4,2)[0]==F(3,52)
    assert exact(2,4,2)[0]>0  # falsifies extending exact uniformity to n=2r
    assert perm_coeff(4,2)==F(4,9)
