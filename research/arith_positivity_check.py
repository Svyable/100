"""Exact small prime-field tests of GL polynomial law and geometric correction."""
from collections import Counter
from fractions import Fraction as F
from itertools import product, permutations, combinations
from math import prod


def polys(q, n):
    if n == 0:
        return [(1,)]
    return [(a,) + b + (1,) for a in range(1, q) for b in product(range(q), repeat=n-1)]


def divrem(a, b, q):
    a = list(a)
    while len(a) >= len(b):
        c = a[-1]
        k = len(a)-len(b)
        for i, x in enumerate(b):
            a[k+i] = (a[k+i]-c*x) % q
        while a and not a[-1]:
            a.pop()
    return tuple(a)


def factors(a, q):
    n = len(a)-1
    out = []
    for d in range(1, n+1):
        for b in polys(q, d):
            if any(not divrem(b, c, q) for j in range(1, d//2+1) for c in polys(q, j)):
                continue
            m = 0
            c = b
            while len(c) <= len(a) and not divrem(a, c, q):
                m += 1
                c = mul(c, b, q)
            if m:
                out.append((d, m))
    assert sum(d*m for d,m in out) == n
    return out


def mul(a, b, q):
    c = [0]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        for j,y in enumerate(b):
            c[i+j] = (c[i+j]+x*y)%q
    return tuple(c)


def law(q, n):
    return {a: prod(F(q**(d*m*(m-1)//2), prod(q**(d*j)-1 for j in range(1,m+1)))
                    for d,m in factors(a,q)) for a in polys(q,n)}


def det(a, indices):
    k = len(indices)
    return sum((-1)**sum(p[i]>p[j] for i in range(k) for j in range(i+1,k)) *
               prod(a[indices[i]][indices[p[i]]] for i in range(k))
               for p in permutations(range(k)))


def census(q,n):
    counts = Counter()
    for entries in product(range(q), repeat=n*n):
        a = [entries[i*n:(i+1)*n] for i in range(n)]
        if det(a, tuple(range(n))) % q == 0:
            continue
        c = tuple(((-1)**k * sum(det(a,s) for s in combinations(range(n),k))) % q
                  for k in range(n,0,-1)) + (1,)
        counts[c] += 1
    size = sum(counts.values())
    assert size == prod(q**n-q**j for j in range(n))
    return size, {a:F(v,size) for a,v in counts.items()}


def tv(a,b):
    return sum(abs(a.get(x,0)-b.get(x,0)) for x in a.keys() | b.keys())/2


def check(q,n):
    p = law(q,n)
    u = {a:F(1,len(p)) for a in p}
    assert sum(p.values()) == 1
    size, observed = census(q,n)
    assert observed == p
    correction = Counter()
    for k in range(n+1):
        w = F(1,q**k) if k == n else F(q-1,q**(k+1))
        fs = polys(q,n-k)
        for a in fs:
            for b,v in law(q,k).items():
                correction[mul(a,b,q)] += w*v/len(fs)
    assert dict(correction) == p
    for r in range(2,n+1):
        e = [a for a in p if all(d>=r for d,m in factors(a,q))]
        pe, ue = sum(p[a] for a in e), sum(u[a] for a in e)
        if ue:
            assert tv({a:p[a]/pe for a in e},{a:u[a]/ue for a in e}) <= F(1,q**r)/pe
    d = tv(p,u)
    assert d <= F(1,q)
    if n>=2:
        assert d>0  # uniform-law negative control
        repeated = (1,)
        for _ in range(n):
            repeated = mul(repeated,(q-1,1),q)
        assert p[repeated] != F(1,(q-1)**n)  # invalid squarefree extrapolation
    print(f'q={q} n={n} GL={size} TV={d}')


if __name__ == '__main__':
    for q,n in [(2,1),(2,2),(2,3),(2,4),(3,2),(3,3),(5,2)]:
        check(q,n)
    p = law(2,4)
    e = {a:v for a,v in p.items() if all(d>=2 for d,m in factors(a,2))}
    pe = sum(e.values())
    assert pe == F(13,45)
    assert tv({a:v/pe for a,v in e.items()},{a:F(1,len(e)) for a in e}) == F(3,52)
