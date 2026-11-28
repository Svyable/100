"""Exact arithmetic controls for M073 regular-kernel finite-host transfer.

Usage: python3 m073_regular_transfer.py [pinned-face-json]
No enormous prime, kernel, or graph is instantiated. This is an author-side
check of finite combinatorics, normalization and exponent arithmetic only.
"""
from fractions import Fraction as F
from itertools import combinations, product
from math import comb
import json
import sys

FACES=((0,1,3),(0,1,9),(0,2,3),(0,2,9),(1,3,10),(1,7,10),(1,7,12),(1,9,12),
       (2,3,4),(2,4,9),(3,4,11),(3,10,11),(4,8,9),(4,8,11),(5,6,7),(5,6,11),
       (5,7,10),(5,10,11),(6,7,12),(6,8,11),(6,8,12),(8,9,12))

def need(test,message):
    if not test: raise ValueError(message)

def connected(vertices,edges):
    reached={min(vertices)}
    while True:
        nxt=reached | {b for a,b in edges if a in reached} | {a for a,b in edges if b in reached}
        if nxt==reached: return reached==set(vertices)
        reached=nxt

def pattern_check(faces):
    need(tuple(tuple(f) for f in faces)==FACES,'face table drift')
    E={(i,13+j) for j,f in enumerate(faces) for i in f}
    V=set(range(35))
    need(len(E)==66 and connected(V,E),'pattern mismatch')
    nonedges=0
    for a,b in combinations(sorted(V),2):
        if (a,b) in E: continue
        rep=lambda v:a if v==b else v
        Q={tuple(sorted((rep(x),rep(y)))) for x,y in E}
        need(all(x!=y for x,y in Q) and connected(V-{b},Q),'bad quotient')
        nonedges+=1
    need(nonedges==529,'nonedge count')
    return nonedges

def rank_one_sign(z,q):
    a,b,c=z
    if (a*c-b*b)%q or not any(z): return 0
    d=a or c
    need(d!=0,'rank-one form without nonzero diagonal')
    return 1 if pow(d,(q-1)//2,q)==1 else -1

def layer_check(q):
    S=list(product(range(q),repeat=3))
    counts={s:sum(rank_one_sign(z,q)==s for z in S) for s in (-1,1)}
    # D=2, r=1: Gaussian factor q+1, each rank-one sign on F_q has (q-1)/2 choices.
    need(all(c==(q*q-1)//2 for c in counts.values()),'signed layer count')
    need(all(F(c,len(S))>=F(1,4*q) for c in counts.values()),'layer lower bound')
    # Fixed-row and fixed-column means of normalized difference kernels.
    for s in (-1,1):
        for x in S:
            n=sum(rank_one_sign(tuple((a-b)%q for a,b in zip(x,y)),q)==s for y in S)
            need(n==counts[s],'translation invariance')
    return counts

def density(E,k,W):
    m=len(W)
    return sum((product_value(W[z[a]][z[b]] for a,b in E)
                for z in product(range(m),repeat=k)),F(0))/m**k

def product_value(xs):
    p=F(1)
    for x in xs:p*=x
    return p

def tree_controls():
    # Equal-mass 2-atom kernels. Path leaf integration and sharp triangle.
    U=((F(1),F(0)),(F(0),F(1)))
    path=[(0,1),(1,2)];triangle=path+[(0,2)]
    mu=density([(0,1)],2,U)
    need(mu==F(1,2) and density(path,3,U)==mu**2 and density(triangle,3,U)==mu**2,'regular tree control')
    W=((F(1),F(1)),(F(1),F(0)))
    mu=density([(0,1)],2,W)
    need(mu==F(3,4) and density(path,3,W)==F(5,8)>mu**2,'irregular falsifier')
    # Exhaustive regular 2-atom rational matrices in steps of 1/4.
    tests=0
    for a,b in product(range(5),repeat=2):
        U=((F(a,4),F(b,4)),(F(b,4),F(a,4)))
        mu=density([(0,1)],2,U)
        for k,E in [(3,path),(3,triangle),(4,[(0,1),(1,2),(2,3),(3,0)])]:
            need(density(E,k,U)<=mu**(k-1),'spanning-tree bound control')
            tests+=1
    # Crossed symmetrization of a rectangular normalized kernel, nonuniform weights.
    # W(x,y) = 1+f(x)g(y), each f and g has zero weighted mean.
    px=(F(1,3),F(2,3)); py=(F(1,2),F(1,3),F(1,6))
    f=(F(1,2),F(-1,4));g=(F(1,3),F(-1,3),F(-1,3))
    w=[[1+x*y for y in g] for x in f]
    need(all(sum(p*v for p,v in zip(py,row))==1 for row in w),'row mean')
    need(all(sum(px[i]*w[i][j] for i in range(2))==1 for j in range(3)),'column mean')
    atoms=list(product(range(2),range(3)))
    for x,y in atoms:
        need(sum(px[xp]*py[yp]*w[x][yp]*w[xp][y] for xp,yp in atoms)==1,'cross regularity')
    return tests

def exponent_check():
    D=7296;r=D//2;b=lambda x:x*(x+1)//2
    LAMBDA=53303404092753966;FQ=319820424557970218
    old=11+LAMBDA+66*14*b(D)*FQ
    regular=11+LAMBDA+33*14*b(D)*FQ
    new=11+LAMBDA+33*(28+14*b(r)*FQ)
    need(comb(35,2)==595 and comb(35,2)-66==529,'collision constants')
    coeff=529+66+F(595**2,2048-595)
    need(coeff<1024,'half-deficit constant')
    need(old==7866423844799423288734694969,'draft exponent mismatch')
    need(new==983437735063533343076530517,'new exponent mismatch')
    need(14*b(r)==93180864 and old>new,'normalization exponents')
    return old,regular,new,coeff

if __name__=='__main__':
    faces=json.load(open(sys.argv[1]))['faces'] if len(sys.argv)>1 else FACES
    print('connected nonedge quotients:',pattern_check(faces))
    bad=list(FACES);bad[0]=(0,1,4)
    try:pattern_check(bad)
    except ValueError:pass
    else:raise RuntimeError('tampered input accepted')
    print('signed rank-one layers q=3,5:',layer_check(3),layer_check(5))
    print('regular tree controls:',tree_controls(),'plus irregular and crossed controls')
    old,reg,new,c=exponent_check()
    print('transfer coefficient:',c,'<1024')
    print('log2 host order exponents: draft, regular only, regular + normalization:')
    print(old,reg,new,sep='\n')
    print('PASS: exact finite controls; no full source-kernel proof or host instantiated')
