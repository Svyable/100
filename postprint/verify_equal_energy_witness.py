from fractions import Fraction as F
from math import factorial,isqrt
def add(a,b): return a[0]+b[0],a[1]+b[1]
def mul(a,b): return a[0]*b[0]-a[1]*b[1],a[0]*b[1]+a[1]*b[0]
def cj(a): return a[0],-a[1]
def scale(a,k): return a[0]*k,a[1]*k
def n2(a): return a[0]**2+a[1]**2
def power(a,n):
    p=(F(1),F(0))
    for _ in range(n): p=mul(p,a)
    return p
t=F(7,1000); eps=F(1,10**9); delta=F(1,10**8); R=32
z=[(0,0),(1,0),(2,0),(0,1)]
d=[F(0),F(-15628817,10**9),F(-62561155,10**9),F(-15628817,10**9)]
for za,da in zip(z,d):
    assert 0<R+da-eps
    assert (R+da-eps)**2<R*R-n2(za)<(R+da+eps)**2
    assert abs(da)+eps<F(1,10)
x=[(-1,0),(1,0),(0,0),(0,0)]
b=[(1,0),(-2,0),(1,0),(0,0)]
c=[(-1,1),(0,-1),(0,0),(1,0)]
p=[F(0)]*4; weight=F(0)
for a in range(4):
    for j in range(4):
        A=add(add(mul(cj(b[a]),b[j]),mul(cj(c[a]),c[j])),scale(mul(cj(x[a]),x[j]),F(-1,16)))
        n=n2(A)*10**12
        upper=F(isqrt(n.numerator//n.denominator)+1,10**6)
        assert upper**2>n2(A)
        weight+=upper
        prod=mul(cj(z[a]),z[j])
        K=(F(prod[0])-F(n2(z[a])+n2(z[j]),2)-(d[a]-d[j])**2/2,F(prod[1]))
        assert 2*eps*F(2,5)/2<delta
        assert n2(K)<(4-delta)**2
        for n in range(4): p[n]+=mul(A,power(K,n))[0]/factorial(n)
assert weight<28 and p[0]==0
poly=sum(p[n]*t**n for n in range(4))
err=28*(t*delta+(4*t)**4/24)/(1-4*t)
assert poly<F(-2068,10**7)
assert poly+err<F(-205,10**6)
assert not p[0]<F(-205,10**6)
print("PASS: exact W(7/1000)<-205/1000000; zero control PASS")
