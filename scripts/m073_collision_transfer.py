"""Check source-pinned M073 rank-one quotient matching counts.

python3 m073_collision_transfer.py [path/to/sidorenko_faces.json]
Standard library. The proof's transfer inequality is not itself a finite-host
witness. Run --help for inputs; invalid/tampered counts fail closed.
"""
import argparse
from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from math import comb
import json

FACES = ((0,1,3),(0,1,9),(0,2,3),(0,2,9),(1,3,10),(1,7,10),(1,7,12),(1,9,12),
         (2,3,4),(2,4,9),(3,4,11),(3,10,11),(4,8,9),(4,8,11),(5,6,7),(5,6,11),
         (5,7,10),(5,10,11),(6,7,12),(6,8,11),(6,8,12),(8,9,12))
EXPECTED = {('point',12):78, ('face',13):231, ('cross',13):220}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def quotient_matching(faces=FACES):
    require(tuple(tuple(f) for f in faces)==FACES, 'pinned face table mismatch')
    V=set(range(35)); P=set(range(13))
    E={(p,13+j) for j,f in enumerate(faces) for p in f}
    require(len(E)==66 and all(len(set(f))==3 for f in faces), 'bad graph')
    counts=Counter()
    for a,b in combinations(range(35),2):
        if (a,b) in E: # an adjacent collision cannot be a homomorphism
            continue
        def rep(x): return a if x==b else x
        C={rep(p) for p in P} # a vertex cover of the quotient
        Q={(rep(x),rep(y)) for x,y in E}
        require(all(x!=y for x,y in Q), 'loop in nonedge quotient')
        adj={c:sorted({y if x==c else x for x,y in Q
                        if (x==c and y not in C) or (y==c and x not in C)}) for c in C}
        # Standard augmenting paths in the cover-to-complement bipartite subgraph.
        # The cover size is also an upper bound on the matching number of
        # the full quotient, even when cross-merging makes it nonbipartite.
        owner={}
        def augment(c, seen):
            for z in adj[c]:
                if z in seen: continue
                seen.add(z)
                if z not in owner or augment(owner[z],seen):
                    owner[z]=c
                    return True
            return False
        for c in sorted(C): augment(c,set())
        require(len(owner)==len(C), ('cover not saturated',a,b,owner))
        require(len(set(owner.values()))==len(owner), 'matching collision')
        require(all(z in adj[c] for z,c in owner.items()), 'nonedge in matching')
        kind='point' if b<13 else 'face' if a>=13 else 'cross'
        counts[kind,len(owner)]+=1
    require(dict(counts)==EXPECTED, ('count mismatch',counts))
    return counts


def rank1_bound(mu):
    require(0<=mu<=1, 'invalid density')
    return 78*mu**12+451*mu**13


def stirling(v,k):
    d=[0]*(v+1); d[0]=1
    for i in range(1,v+1):
        d=[0]+[j*d[j]+d[j-1] for j in range(1,v+1)]
    return d[k]


def sufficient_gap(mu,n):
    """Upper bound on required deficit, not a deficit or a witness."""
    require(0<mu<=1 and type(n) is int and n>=35,'invalid parameters')
    return ((rank1_bound(mu)+66*mu**66)/n +
            sum((Fraction(stirling(35,35-r),n**r)*mu**max(1,13-r)
                 for r in range(2,34)),Fraction(0)))


def small_control():
    # Verify exact collision-partition identity for the path with three
    # vertices and a symmetric two-label kernel. n=3, two labels, all 8
    # simple host edge sets, all 8 label tuples. No random sampling.
    n=3; W=((Fraction(1,4),Fraction(2,3)),(Fraction(2,3),Fraction(3,4)))
    mu=sum((x for row in W for x in row),Fraction(0))/4
    tau=sum((W[a][b]*W[b][c] for a,b,c in product(range(2),repeat=3)),Fraction(0))/8
    edges=list(combinations(range(n),2)); host_mean=Fraction(0); mass=Fraction(0)
    for labels in product(range(2),repeat=n):
        for bits in product((0,1),repeat=len(edges)):
            p=Fraction(1,2**n); chosen=set()
            for (a,b),bit in zip(edges,bits):
                w=W[labels[a]][labels[b]];p*=w if bit else 1-w
                if bit: chosen.add((a,b))
            mass+=p
            h=sum(tuple(sorted((a,b))) in chosen and tuple(sorted((b,c))) in chosen
                  for a,b,c in product(range(n),repeat=3))
            host_mean+=p*Fraction(h,n**3)
    p0=Fraction(n*(n-1)*(n-2),n**3); p1=Fraction(n*(n-1),n**3)
    require(mass==1 and host_mean==p0*tau+p1*mu,'collision identity control failed')
    # Nonadjacent endpoint merge repeats a host edge: contribution is mu,
    # not E[W**2], and not tau. Adjacent merges contribute zero.
    wrong=sum((w*w for row in W for w in row),Fraction(0))/4
    require(wrong!=mu and host_mean!=p0*tau+p1*wrong,'tamper survived')
    require(stirling(35,34)==595 and stirling(35,33)==comb(35,3)+3*comb(35,4)==163625,
            'Stirling count')
    return host_mean


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('faces',nargs='?');a=p.parse_args()
    faces=json.load(open(a.faces))['faces'] if a.faces else FACES
    c=quotient_matching(faces)
    # Adversarial source tampering: one point changed, must reject.
    bad=list(FACES);bad[0]=(0,1,4)
    try: quotient_matching(bad)
    except ValueError: pass
    else: raise RuntimeError('tampered pattern accepted')
    print('rank-one counts:', sorted(c.items()))
    print('exact three-vertex collision control:', small_control())
    print('PASS: 529 quotient cover-saturating matchings, exact sampling control, tamper rejection')
    # Illustration only: hypothetical mu=1/2 and n=10^12, not an actual counterkernel.
    mu=Fraction(1,2);n=10**12
    print('illustrative bound coefficient (n times required gap):',float(n*sufficient_gap(mu,n)))


if __name__=='__main__': main()
