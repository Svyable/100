from fractions import Fraction as F
from math import factorial

def rough(N,r):
    p=[F(1)]+[F(0)]*N
    for n in range(r,N+1):
        p[n]=((n-1)*p[n-1]+p[n-r])/n
    return p

def cap(r):
    if r==2: return F(675,1936)
    if r==3: return F(19,56)
    return max(F(2*(r-1),(r+1)**2), F(2*(2*r-1),r*(3*r-1)))

def main():
    N=180
    count=0
    for r in range(2,41):
        p,z=rough(N,r),rough(N,r+1)
        target=F(2*r,(r+1)**2)
        assert target-cap(r)>=F(1,40*r*r)
        for n in range(r,N+1):
            # independent direct sum recurrence
            assert n*p[n]==sum(p[:n-r+1])
            c=p[n-r]*z[n]/(r*p[n]**2)
            if n==2*r: assert c==target
            else: assert c<=cap(r)<target
            count+=1
        # compare recurrence to direct enumeration of permutations on <=8 elements
    from itertools import permutations
    brute=0
    for n in range(2,9):
        hist={r:0 for r in range(2,n+1)}
        for perm in permutations(range(n)):
            seen=set(); shortest=n
            for i in range(n):
                if i in seen: continue
                j=i;k=0
                while j not in seen:
                    seen.add(j); k+=1; j=perm[j]
                shortest=min(shortest,k)
            for r in hist:
                if shortest>=r: hist[r]+=1
            brute+=1
        for r,v in hist.items(): assert rough(n,r)[n]==F(v,factorial(n))
    # Negative control: actual finite-field maximum need not follow leading coefficient.
    assert F(15,188)>F(3,52)
    print('exact coefficient cases:',count,'permutations enumerated:',brute)
    for r in (2,3,4,5,10,40): print(r, F(2*r,(r+1)**2), cap(r), F(2*r,(r+1)**2)-cap(r))
if __name__=='__main__': main()
