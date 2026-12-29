"""Independent exact arithmetic checks for one exceptional row, with column l1 budget."""
from fractions import Fraction as F
from itertools import product
from random import Random
from collections import Counter
stats=Counter()

def kernel(M,n):
    rows=[list(map(F,r)) for r in M]
    pivots=[]
    for j in range(n):
        p=len(pivots)
        k=next((i for i in range(p,len(rows)) if rows[i][j]),None)
        if k is None:continue
        rows[k],rows[p]=rows[p],rows[k]
        x=rows[p][j]
        rows[p]=[a/x for a in rows[p]]
        for i in range(len(rows)):
            if i!=p and rows[i][j]:
                rows[i]=[a-rows[i][j]*b for a,b in zip(rows[i],rows[p])]
        pivots.append(j)
    j=next(j for j in range(n) if j not in pivots)
    v=[F(0)]*n
    v[j]=1
    for i,k in enumerate(pivots):v[k]=-rows[i][j]
    assert all(dot(v,r)==0 for r in M)
    return v

def dot(x,y):return sum(a*b for a,b in zip(x,y))
def mass(r):return sum(map(abs,r))
def restrict(r,S):return [r[j] for j in S]
def mixed(r):return min(r)<0<max(r)
def times(x,y):return [a*b for a,b in zip(x,y)]

def cancel(M,n):
    if not M:return [1]*n
    v=kernel(M,n)
    Z=[i for i,a in enumerate(v) if not a]
    y=cancel([restrict(r,Z) for r in M if not any(times(r,v))],len(Z))
    z=[1 if a>0 else -1 for a in v]
    for i,s in zip(Z,y):z[i]=s
    assert all(mixed(times(z,r)) for r in M)
    return z

def sweep(M,u,B,b=0):
    assert abs(b)<=sum(u) and all(mixed(r) for r in M)
    if mass(u)<=B:
        return [-1 if b>=0 else 1]*len(u)
    stats["sweeps"]+=1
    C=[]
    for row in M:
        r=row[:]
        i=r.index(min(r) if sum(r)>=0 else max(r))
        r[i]-=sum(r)
        C.append(r)
    v=kernel([r[:-1] for r in C],len(u)-1)+[0]
    for t in sorted(set(v)):
        z=[1 if a>t else -1 for a in v]
        if b+dot(u,z)<=0:break
    Z=[i for i,a in enumerate(v) if a==t]
    if len(Z)>1:stats["ties"]+=1
    E=[restrict(r,Z) for r in M if not any(a for a,d in zip(r,v) if d!=t)]
    if E:stats["inherited"]+=1
    for i in Z:z[i]=0
    y=sweep(E,restrict(u,Z),B,b+dot(u,z))
    for i,s in zip(Z,y):z[i]=s
    assert abs(b+dot(u,z))<=B and all(mixed(times(z,r)) for r in M)
    return z

def solve(A,B):
    u=A[0]
    assert all(mass(c)<=B for c in zip(*A))
    assert all(sum(sorted(map(abs,r),reverse=True)[:max(0,len([a for a in r if a])-2)])<=B for r in A[1:])
    M=[[a if mass(r)<=B+2*abs(a) else 0 for a in r] for r in A[1:] if mass(r)>B]
    assert all(mass(r)>B for r in M)
    x=cancel(M,len(u))
    if dot(x,u)<0:x=[-a for a in x]
    y=times(x,sweep([times(x,r) for r in M],times(x,u),B))
    assert all(abs(s)==1 for s in y) and max(abs(dot(r,y)) for r in A)<=B
    stats["matrices"]+=1

rng=Random(390)
for _ in range(5000):
    n=rng.randrange(4,26)
    A=[[rng.randint(-6,6) for j in range(n)]]
    left=[12-abs(a) for a in A[0]]
    for layer in range(2):
        order=list(range(n))
        rng.shuffle(order)
        for k in range(0,n,3):
            row=[0]*n
            for j in order[k:k+3]:
                a=left[j] if layer else rng.randint(0,left[j])
                row[j]=rng.choice((-a,a))
                left[j]-=a
            A.append(row)
    solve(A,12)
for n in range(2,32):
    solve([[2]*(2*n)]+[[3 if j//2==i else 0 for j in range(2*n)] for i in range(n)],5)
loads=[max(abs(s[i]+s[(i+1)%7]+s[(i+3)%7]) for i in range(7)) for s in product((-1,1),repeat=7)]
assert min(loads)==max(loads)==3
print(stats,"Fano signings",len(loads))
