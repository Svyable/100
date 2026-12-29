"""Independent small checks with exact integer arithmetic."""
from itertools import product, combinations
from random import Random
from collections import Counter
rng=Random(390)

def valid(matrix, signs, bounds):
    return all(abs(sum(a*b for a,b in zip(row,signs)))<=m for row,m in zip(matrix,bounds))
def verify(cols):
    matrix=list(zip(*cols))
    bounds=[sum(sorted(map(abs,row),reverse=True)[:2]) for row in matrix]
    assert any(valid(matrix,s,bounds) for s in product((-1,1),repeat=len(cols)))
# Up to whole-column sign. Zero entries and arbitrary endpoint signs allowed.
pool=[v for v in product(range(-2,3),repeat=3)
      if sum(x!=0 for x in v)<=2 and next((x for x in v if x),1)>0]
from itertools import combinations_with_replacement
n=0
for cols in combinations_with_replacement(pool,4):
    verify(cols)
    n+=1
print('3 by 4 column multisets',n)
for _ in range(1000):
    N=rng.randrange(2,9)
    cols=[]
    for j in range(rng.randrange(3,12)):
        v=[0]*N
        for i in rng.sample(range(N),2):
            v[i]=rng.randrange(-100,101)
        cols.append(v)
    verify(cols)
print('Seeded arbitrary weights',1000)
# Negative control. Reducing both row caps from 4 to 3 fails.
assert not any(valid([[2,2],[2,-2]],s,[3,3]) for s in product((-1,1),repeat=2))
# Build the complete matrix as 4n columns rather than using the block criterion.
for n in range(1,5):
    rows=[[0]*(4*n) for _ in range(2*n)]
    for i in range(n):
        for j in [i,i+n]:
            rows[2*i][j]=2
            rows[2*i+1][j]=-2
        rows[2*i][2*n+i]=rows[2*i+1][2*n+i]=2
        rows[2*i+1][3*n+i]=rows[(2*i+2)%(2*n)][3*n+i]=1
    assert valid(rows,[1]*(2*n)+[0]*(2*n),[4]*(2*n))
    costs=Counter(s[:2*n].count(-1) for s in product((-1,1),repeat=4*n) if valid(rows,s,[4]*(2*n)))
    assert costs==Counter({n:2**(3*n)})
    print('cycle blocks, cost histogram',n,dict(costs))
