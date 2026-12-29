"""Exact integer tests for heterogeneous ownership contraction and lifting."""
from random import Random
from itertools import product
from collections import Counter
rng = Random(39077)
stats = Counter()
def solve(a,t,m):
    n=len(t)
    for i in range(n):
        order=sorted((j for j,x in enumerate(a) if abs(x[i])>t[i]),
                     key=lambda j: -abs(a[j][i]))
        if len(order)<2: continue
        j,k = order[:2]
        s = -1 if a[j][i]*a[k][i]>0 else 1
        b=[v.copy() for v in a]
        b[k]=[0]*n
        b[j]=[x+s*y for x,y in zip(a[j],a[k])]
        b[j][i]=0
        collision = any(a[j][r] and a[k][r] for r in range(n) if r!=i)
        if collision:
            stats['collision']+=1
            b[j]=[0]*n
        else:
            assert all(abs(x)<=lim for x,lim in zip(b[j],t))
        f=m.copy()
        f[i]=abs(a[k][i])
        stats['pairs']+=1
        y=solve(b,t,f)
        for sign in ([1,-1] if collision else [y[j]]):
            y[j]=sign
            y[k]=s*sign
            if valid(a,t,m,y):return y
        raise AssertionError('lift failed')
    stats['terminal']+=1
    for y in product((1,-1),repeat=len(a)):
        if valid(a,t,m,y): return list(y)
    raise AssertionError('terminal failed')
def valid(a,t,m,y):
    return all(abs(sum(v[i]*z for v,z in zip(a,y)))<=t[i]+m[i] for i in range(len(t)))
for _ in range(5000):
    n=rng.randrange(2,9)
    t=[rng.randrange(0,9) for i in range(n)]
    m=[x+rng.randrange(0,9) for x in t]
    a=[]
    for _j in range(rng.randrange(1,13)):
        x=[0]*n
        i,k=rng.sample(range(n),2)
        x[i]=rng.randint(-m[i],m[i])
        x[k]=rng.randint(-t[k],t[k])
        a.append(x)
    y=solve(a,t,m)
    assert valid(a,t,m,y)
print(stats)
