"""Independent integer checks, Python 3.11+, no Lean dependencies."""
from itertools import product, combinations_with_replacement
from random import Random
from collections import Counter

def face_witness(n, labels):
    # Face coordinates are +1, -1 or 0 (free). Check by increasing dimension.
    L = {a:{b} for a,b in labels.items()}
    for k in range(1,n+1):
        for a in product((-1,0,1),repeat=n):
            if a.count(0)!=k:continue
            i=a.index(0)
            b=L[a[:i]+(1,)+a[i+1:]] | L[a[:i]+(-1,)+a[i+1:]]
            L[a]=b
            if len(b)>=2*k and b=={-x for x in b}:
                return k,a,b
    raise AssertionError(labels)

def check(A):
    m,n=len(A),len(A[0])
    B=max(sum(abs(row[j]) for row in A) for j in range(n))
    labels={}
    load={}
    for x in product((-1,1),repeat=n):
        t=[sum(a*b for a,b in zip(r,x)) for r in A]
        i=max(range(m),key=lambda i:abs(t[i]))
        labels[x]=(i+1)*((1 if t[i]>0 else -1) if t[i] else x[0])
        load[x]=abs(t[i])
    k,a,b=face_witness(n,labels)
    # Pick a participating row of minimum absolute mass on this face.
    mass=lambda i:sum(abs(v) for v,d in zip(A[i-1],a) if not d)
    i=min(map(abs,b),key=mass)
    assert mass(i)<=B
    vals=[load[x] for x,l in labels.items() if abs(l)==i and
          all(t==0 or t==s for t,s in zip(a,x))]
    assert min(vals)<=mass(i) and min(load.values())<=B
    return k

rng=Random(444)
for n,m in [(2,3),(3,4)]:
    V=list(product((-1,1),repeat=n-1))
    stats=Counter()
    for z in product([a for i in range(1,m+1) for a in [i,-i]],repeat=len(V)):
        L={(s,)+tuple(s*b for b in x):s*l for s in (-1,1) for x,l in zip(V,z)}
        stats[face_witness(n,L)[0]]+=1
    print("odd maps",n,m,sum(stats.values()),stats)
pool=[x for x in product(range(-2,3),repeat=3)
      if sum(map(abs,x))<=3 and next((a for a in x if a),1)>0]
stats=Counter(check(list(zip(*cols))) for cols in combinations_with_replacement(pool,3))
print("multisets",len(pool),sum(stats.values()),stats)
for sparse in [True,False]:
    stats=Counter()
    for _ in range(750):
        m,n=rng.randrange(4,10),rng.randrange(4,9)
        A=[[0]*n for _ in range(m)]
        for j in range(n):
            for i in rng.sample(range(m),3 if sparse else m):
                A[i][j]=rng.choice([-1,1])*rng.randrange(1,20)
        stats[check(A)]+=1
    print("three-sparse" if sparse else "dense",sum(stats.values()),stats)
F=[[int((j-i)%7 in {0,1,3}) for j in range(7)] for i in range(7)]
assert all(max(abs(sum(x*y for x,y in zip(row,s))) for row in F)==3
           for s in product((-1,1),repeat=7))
print("Fano 128 / witness dimension",check(F))
