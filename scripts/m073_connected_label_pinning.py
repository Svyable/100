"""Reconstruct connected-label pinning certificate with only Python stdlib.

Run: python3 scripts/m073_connected_label_pinning.py data/reference/sidorenko_faces.json
The uniform rank-layer error estimate is NOT verified by this checker.
"""
import json
import sys
from collections import defaultdict, Counter
from itertools import combinations
from math import ceil

PINNED = ((0,1,3),(0,1,9),(0,2,3),(0,2,9),(1,3,10),(1,7,10),(1,7,12),(1,9,12),
          (2,3,4),(2,4,9),(3,4,11),(3,10,11),(4,8,9),(4,8,11),(5,6,7),(5,6,11),
          (5,7,10),(5,10,11),(6,7,12),(6,8,11),(6,8,12),(8,9,12))

def require(ok, message):
    if not ok:
        raise ValueError(message)

def reconstruct(faces):
    require(tuple(map(tuple,faces)) == PINNED, "source faces changed")
    edges = [(v,13+j) for j,f in enumerate(faces) for v in f]
    adj = [[] for _ in range(35)]
    for i,j in edges:
        adj[i].append(j)
        adj[j].append(i)
    require(len(edges)==66 and max(map(len,adj))==6, "incidence drift")
    pair = defaultdict(set)
    for k,(v,j) in enumerate(edges):
        for w in faces[j-13]:
            if w!=v:
                pair[tuple(sorted((v,w)))].add(k)
    U=list(pair.values())
    require(len(U)==33 and all(len(u)==4 for u in U), "pair graph drift")
    C=[tuple(i for i,u in enumerate(U) if k in u) for k in range(66)]
    require(all(len(c)==2 for c in C), "corner not an edge")
    reached={0}
    for _ in U:
        for a,b in C:
            if a in reached or b in reached:
                reached.update((a,b))
    require(len(reached)==33, "label graph disconnected")
    M=[U[a]|U[b] for a,b in C]
    require(all(len(m)==7 for m in M), "wrong support size")
    require(all(U[i]==set.intersection(*(M[k] for k in U[i])) for i in range(33)),
            "identity support intersection")
    return edges,adj

def moments():
    # The two branches have masses with common denominator 512.
    # Distinguished bit is 64, Gamma is bits 0..5.
    count=0
    for sig in (-1,1):
        for a in range(128):
            for b in range(128):
                u,r=a|b,a^b
                n=0
                for s in (127,63):
                    if u&~s: continue
                    for x in range(128):
                        if x&~s: continue
                        weight=(1 if s==127 else 2)*(2+(sig if s==127 else -sig)*
                                  (-1)**((x&63).bit_count()))
                        n+=weight*(-1)**((x&r).bit_count())
                expected=0
                if r==0: expected=256 if u&64 else 512
                elif r==63 and u&64: expected=sig*128
                require(n==expected, "overlap moment mismatch")
                if n and a and b:
                    require(b in (a,a^63), "transition violation")
                if n:
                    require(bool(a)==bool(b), "empty-nonempty moment")
                count+=1
    return count

def scores(edges,adj):
    colors=[int(v>=13) for v in range(35)]
    vs=[0]*35
    es=[[0]*22 for _ in range(13)]
    counts=[]
    for t in range(4):
        hist=[Counter(colors[w] for w in a) for a in adj]
        weight=1856**(3-t)
        for v,h in enumerate(hist):
            vs[v]-=weight*sum(x*x for x in h.values())
        for i in range(13):
            for j in range(22):
                es[i][j]+=2*weight*(hist[i][colors[13+j]]+hist[13+j][colors[i]])
        signatures=[(c,tuple(sorted(h.items()))) for c,h in zip(colors,hist)]
        ids={s:i for i,s in enumerate(sorted(set(signatures)))}
        colors=[ids[s] for s in signatures]
        counts.append((len(set(colors[:13])),len(set(colors[13:]))))
    require(counts==[(3,1),(3,7),(13,7),(13,22)], "refinement mismatch")
    a=[x-min(vs[:13]) for x in vs[:13]]
    b=[x-min(vs[13:]) for x in vs[13:]]
    mx=max(map(max,es))
    ell=[[mx-x for x in row] for row in es]
    eid=sum(a)+sum(b)-sum(ell[i][j-13] for i,j in edges)
    B=13*max(a)+22*max(b)-eid
    require((max(a),max(b),eid,B)==(127937502468,20679552,115295183886,1548347298342),
            "source score mismatch")
    return B,counts

def bounds(B):
    require(13*6**22*3**12<2**80, "homomorphism bound")
    require(127*2**32<2**39, "label bound")
    Z=280+253*B
    E=(Z+42+8)//9
    require(9*E>=Z+42 and 9*(E-1)<Z+42, "dilution ceiling")
    A=Z+13*E
    L=A+1
    Fq=2+6*(A+241071)
    host=11+L+33*(28+93180864*Fq)
    require((Z,E,A,L,Fq,host)==(391731866480806,43525762942317,
             957566784730927,957566784730928,5745400709831990,
             17666926272513384845030743), "parameter mismatch")
    return Z,E,A,L,Fq,host

def main():
    faces=json.load(open(sys.argv[1]))["faces"] if len(sys.argv)>1 else PINNED
    edges,adj=reconstruct(faces)
    bad=list(PINNED);bad[0]=(0,1,4)
    try:
        reconstruct(bad)
    except ValueError:
        pass
    else:
        raise ValueError("tampered pattern accepted")
    print("moments:",moments())
    B,counts=scores(edges,adj)
    print("round counts:",counts,"B_pin:",B)
    print("Z,E,A,Lambda,Fq,host log2:",bounds(B))
    print("PASS: finite controls only; geometric rank-layer proof not checked")

if __name__=="__main__":
    main()
