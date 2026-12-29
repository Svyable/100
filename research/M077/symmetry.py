from build_tile import opt
from math import isqrt
def bound(n):
    vs,p=opt(n)
    D=10**12
    P=dict(zip(vs,[round(float(x)*10**12) for x in p]))
    assert min(P.values())>0
    mass=dict.fromkeys(vs,0)
    count=dict.fromkeys(vs,0)
    for i in range(n//2):
        for j in range(n//2):
            t=[tuple(sorted((i+a,j+b))) for a,b in [(0,0),(1,0),(1,1),(0,1)]]
            s=sum(P[v]**2 for v in t)
            w=[isqrt((D*P[v])**2//s) for v in t]
            assert sum(x*x for x in w)<=D**2
            for v,x in zip(t,w):
                mass[v]+=x
                count[v]+=1
    L=min((3 if v==(0,0) else 4)*mass[v]//count[v] for v in vs)
    print('exact lower',L,D,flush=True)
if __name__=='__main__':
    import sys
    bound(int(sys.argv[1]))
