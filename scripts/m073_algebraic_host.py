"""Exact controls for deterministic polynomial host rounding; no source host instantiated."""
from itertools import product, combinations
from collections import Counter
from fractions import Fraction as F
from math import comb
FACES=((0,1,3),(0,1,9),(0,2,3),(0,2,9),(1,3,10),(1,7,10),(1,7,12),(1,9,12),(2,3,4),(2,4,9),(3,4,11),(3,10,11),(4,8,9),(4,8,11),(5,6,7),(5,6,11),(5,7,10),(5,10,11),(6,7,12),(6,8,11),(6,8,12),(8,9,12))
E=tuple((x,13+j) for j,f in enumerate(FACES) for x in f)
def need(b,msg):
    if not b: raise ValueError(msg)
def rank(A,q):
    A=[list(row) for row in A]; r=0
    for j in range(len(A[0])):
        i=next((i for i in range(r,len(A)) if A[i][j]%q),None)
        if i is None: continue
        A[r],A[i]=A[i],A[r]; z=pow(A[r][j]%q,-1,q); A[r]=[(z*x)%q for x in A[r]]
        for i in range(r+1,len(A)):
            z=A[i][j]; A[i]=[(a-z*b)%q for a,b in zip(A[i],A[r])]
        r+=1
        if r==len(A): break
    return r
def edge_rank(edges,ids,d,q):
    A=[]
    for a,b in edges:
        row=[0]*(len(ids)*d)
        for u,v in ((a,b),(b,a)):
            for j in range(d): row[u*d+j]=pow(ids[v],j,q)
        A.append(row)
    return rank(A,q)
def forest_groups(edges,ids):
    parents={}
    def root(g,x):
        while (g,x) in parents:x=parents[g,x]
        return x
    for a,b in edges:
        g=tuple(sorted((ids[a],ids[b]))); x,y=root(g,a),root(g,b)
        if x==y:return False
        parents[g,x]=y
    return True
def eval_poly(p,i,q):return sum(c*pow(i,j,q) for j,c in enumerate(p))%q
def graph(W,q,d):
    # W is an equal-mass list of rational labels, including duplicate types.
    # Caller supplies prime q. No graph search, no random bits.
    vs=list(product(range(len(W)),range(q),product(range(q),repeat=d)))
    A=[]
    for x in vs:
        row=[]
        for y in vs:
            i,a,p=x;j,b,r=y
            s=(eval_poly(p,b,q)+eval_poly(r,a,q))%q
            row.append(int(x!=y and s < q*W[i][j]//1))
        A.append(row)
    return A
def main():
    deg=Counter(u for e in E for u in e); d=max(deg.values()); need(len(E)==66 and len(deg)==35,'pattern drift')
    print('degrees',sorted(Counter(deg.values()).items()),'maximum',d)
    c4=sum(comb(sum(x in f and y in f for f in FACES),2) for x,y in combinations(range(13),2));print('C4',c4)
    # independent Gaussian-elimination check on all 529 nonedge and 66 edge single collisions,
    # with distinct remaining colors in F_37. Each must retain full edge rank.
    for a,b in combinations(range(35),2):
        ids=list(range(35));ids[b]=ids[a]
        need(forest_groups(E,ids) and edge_rank(E,ids,d,37)==66,'single collision loses independence')
    print('595 single collisions full rank')
    # Exhaustive all colorings of C4 over two prime fields; cycle criterion predicts rank.
    C=((0,1),(1,2),(2,3),(3,0));counts={}
    for q in (2,3,5):
        bad=0
        for ids in product(range(q),repeat=4):
            full=edge_rank(C,ids,2,q)==4
            need(full==forest_groups(C,ids),'C4 criterion disagreement')
            bad+=not full
        need(bad==q*q,'C4 alternating collision count');counts[q]=bad
    print('C4 bad colorings',counts)
    # Exact test of adjacency, loop correction, symmetric edge density.
    W=((F(1,3),F(2,3)),(F(2,3),F(1,3)));q=3;A=graph(W,q,2);n=len(A)
    need(all(not A[i][i] for i in range(n)) and all(A[i][j]==A[j][i] for i in range(n) for j in range(n)),'invalid adjacency')
    p=F(sum(map(sum,A)),n*n);mu=F(1,2)
    need(mu-F(1,n)<=p<=mu,'density bound')
    print('explicit toy graph',n,'vertices, p=',p)
    # Adversary: for alternating colors the four sums satisfy e01-e12+e23-e30=0;
    # a desired edge-label tuple (1,0,0,0) cannot occur.
    need(edge_rank(C,(0,1,0,1),2,3)==3,'alternating obstruction not detected')
    # degree insufficient: star with distinct colors at leaves is still independent via leaf variables;
    # K_3,3 degree 1 polynomial forces dependencies even with distinct colors.
    K=tuple((a,b) for a in range(3) for b in range(3,6))
    need(forest_groups(K,range(6)) and edge_rank(K,range(6),1,7)<9,'degree ablation not detected')
    B=3*comb(35,4);print('B=',B,'PASS')
if __name__=='__main__':main()
