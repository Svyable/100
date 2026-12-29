"""Direct signed matrix tests scaled by 4*3**(m-1) times sqrt(2)."""
from itertools import product
for m in range(1,9):
    c=4*3**(m-1)
    edges=[]
    for side in range(2):
        for i in range(m):
            g=3**(m-1-i)
            a,b=c-2*g,c+g
            assert a*a+b*b<=2*c*c
            j=side*(m+1)+i
            edges.append((j,j+1,a,b))
    def ok(signs,bridge=None):
        rows=[0]*(2*m+2)
        for (j,k,a,b),s in zip(edges,signs):
            rows[j]+=a*s
            rows[k]+=b*s
        if bridge:
            pol,u=bridge
            rows[m]+=u*c
            rows[-1]+=u*pol*c
        return max(map(abs,rows))<=2*c
    old=[s for s in product([-1,1],repeat=2*m) if ok(s)]
    assert len(old)==4
    for x in old:
        pol=1 if x[m-1]!=x[-1] else -1
        # The new edge touches only the two inside leaves. Their old
        # single incident coefficient never exceeded the budget.
        costs=[sum(a!=b for a,b in zip(x,y)) for y in old for u in [-1,1] if ok(y,(pol,u))]
        assert costs==[m,m],costs
    print('edge count per path',m,'old starts',len(old),'forced edits',m)
