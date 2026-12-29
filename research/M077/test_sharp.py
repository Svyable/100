"""Exact signed-integer construction for support at most two, column l1 <= B.
Zero columns are deleted. Each recursion removes at least one column.
Run python3 test_sharp.py without third party packages.
"""
from collections import Counter
from itertools import combinations_with_replacement,product
from random import Random

stats=Counter()
def solve(A,B,pivot=None):
    n=len(A)
    if n==0:return []
    m=len(A[0])
    cols=[[(i,x) for i,x in enumerate(a) if x] for a in A]
    assert all(len(c)<=2 and sum(abs(x) for i,x in c)<=B for c in cols)
    def load(y,i):return sum(a[i]*s for a,s in zip(A,y))
    def smaller(k,p=None,j=None,v=None):
        C=[v if i==j else a for i,a in enumerate(A) if i!=k]
        y=solve(C,B,p)
        y.insert(k,0)
        return y
    def verify(y):
        assert len(y)==n and all(abs(s)==1 for s in y)
        assert all(abs(load(y,i))<=B for i in range(m))
        if pivot is not None:
            assert abs(load(y,pivot))<=max(abs(a[pivot]) for a in A)
        return y
    active={i for c in cols for i,x in c}
    if not active:return verify([1]*n)
    incoming={}
    for j,c in enumerate(cols):
        if len(c)!=2:continue
        for (r,w),(i,a) in (c,c[::-1]):
            if 2*abs(w)>B: incoming[i]=(r,j)
    sources=active-set(incoming)
    if sources:
        i=pivot if pivot in active else min(sources)
        assert i in sources
        order=sorted((j for j in range(n) if A[j][i]),key=lambda j:-abs(A[j][i]))
        if len(order)==1:
            stats['leaf']+=1
            j=order[0]
            y=smaller(j)
            for u in [1,-1]:
                y[j]=u
                if all(abs(load(y,k))<=B for k,x in cols[j]):return verify(y)
            raise AssertionError()
        j,k=order[:2]
        s=1 if A[j][i]*A[k][i]<0 else -1
        v=[x+s*z for x,z in zip(A[j],A[k])]
        v[i]=0
        stats['contract']+=1
        if any(x and z and r!=i for r,(x,z) in enumerate(zip(A[j],A[k]))):
            stats['collision']+=1
        y=smaller(k,i,j,v)
        y[k]=s*y[j]
        return verify(y)
    # A cycle of distinct owners. The column indexed by i has its heavy end at f(i).
    path=[]
    k=min(active)
    while k not in path:
        path.append(k)
        k=incoming[k][0]
    T=path[path.index(k):]
    f={i:incoming[i][0] for i in T}
    e={i:incoming[i][1] for i in T}
    removed=set(e.values())
    assert len(removed)==len(T)
    stats['cycle']+=1
    stats['max_cycle']=max(stats['max_cycle'],len(T))
    it=iter(solve([a for j,a in enumerate(A) if j not in removed],B))
    y=[0 if j in removed else next(it) for j in range(n)]
    for i in sorted(T,key=lambda i:abs(A[e[i]][f[i]])):
        r=f[i]
        b=A[e[i]][r]
        a=A[e[r]][r]
        t=load(y,r)
        y[e[i]]= -1 if t*b>0 else 1
        if not y[e[r]]:
            assert abs(a)+abs(b)<=B
            assert abs(t+y[e[i]]*b)+abs(a)<=B
    return verify(y)

if __name__=='__main__':
    pool=[c for c in product(range(-3,4),repeat=3)
          if sum(a!=0 for a in c)<=2 and sum(map(abs,c))<=3 and next((a for a in c if a),1)>0]
    count=0
    for cols in combinations_with_replacement(pool,4):
        solve(cols,3)
        count+=1
    print('Exhaustive multisets',count)
    rng=Random(390)
    for _ in range(5000):
        m=rng.randrange(2,13)
        n=rng.randrange(1,30)
        B=rng.randrange(1,201)
        cols=[]
        for j in range(n):
            i,k=rng.sample(range(m),2)
            a=[0]*m
            b=rng.randint(0,B)
            a[i]=rng.choice((-b,b))
            a[k]=rng.choice((-1,1))*rng.randint(0,B-b)
            cols.append(a)
        solve(cols,B)
    for n in (2,10,50,100):
        A=[[3*(i==j)-(i==(j+1)%n) for i in range(n)] for j in range(n)]
        solve(A,4)
    print('Seeded 5000 + 4 directed cycles',stats)
    # Equal columns up to one relative sign attain B=2.
    assert all(max(abs(s+t),abs(s-t))==2 for s,t in product([-1,1],repeat=2))
