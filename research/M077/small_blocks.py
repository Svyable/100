"""Exhaustive signed four-regular supports up to order six, modulo relabelling
of the support and sign flips at vertices of the bipartite incidence graph."""
from itertools import product
from collections import Counter

def check(n,parts):
    missing = [set() for _ in range(n)]
    if n==5:
        missing=[{i} for i in range(n)]
    if n==6:
        start=0
        for p in parts:
            for i in range(p):
                missing[start+i]={start+i,start+(i+1)%p}
            start+=p
    rows=[[j for j in range(n) if j not in m] for m in missing]
    assert all(len(r)==4 for r in rows)
    assert all(sum(j in r for r in rows)==4 for j in range(n))
    parent=list(range(2*n))
    def find(i):
        while i!=parent[i]: i=parent[i]
        return i
    free=[]
    for i,r in enumerate(rows):
        for j in r:
            a,b=find(i),find(n+j)
            if a!=b: parent[a]=b
            else: free.append((i,j))
    assert len(free)==2*n+1
    masks=[sum(1<<j for j in r) for r in rows]
    # Bit x in good[i][b] says column signs x mix row i of negative mask b.
    good=[{b:sum(1<<x for x in range(1<<(n-1)) if 0<((x^b)&m)<m)
           for b in range(1<<n) if b&m==b} for m in masks]
    counts=Counter()
    for bits in product((0,1),repeat=len(free)):
        neg=[0]*n
        for bit,(i,j) in zip(bits,free):
            neg[i]|=bit<<j
        feasible=(1<<(1<<(n-1)))-1
        for i,b in enumerate(neg): feasible&=good[i][b]
        assert feasible
        counts[feasible.bit_count()]+=1
    print(n,parts,sum(counts.values()),min(counts))
    return sum(counts.values())

if __name__=='__main__':
    print('order, missing cycle partition, patterns, min signing pairs')
    total=check(4,())+check(5,())+sum(check(6,p) for p in [(6,),(4,2),(3,3),(2,2,2)])
    print('total',total)
