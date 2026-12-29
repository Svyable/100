import numpy as np
def grid(n):
 from itertools import product
 faces=[]
 for ax in range(3):
  for k in (0,n):
   for i,j in product(range(n),repeat=2):
    f=[]
    for a,b in [(0,0),(1,0),(1,1),(0,1)]:
     t=[i+a,j+b];t.insert(ax,k);f.append(tuple(t))
    faces.append(f)
 return faces

def opt(n):
 import scipy.sparse as sp
 import scipy.sparse.linalg as sla
 assert n%2==0
 m=n//2
 vs=[(i,j) for i in range(m+1) for j in range(i,m+1)]
 ids={v:k for k,v in enumerate(vs)}
 F=np.array([[ids[tuple(sorted((i+a,j+b)))] for a,b in [(0,0),(1,0),(1,1),(0,1)]] for i in range(m) for j in range(m)])
 deg=np.bincount(F.flatten())/4;deg[0]=1/3
 p=np.ones(len(vs))
 for k in range(100):
  w=p[F]; d=np.linalg.norm(w,axis=1);w/=d[:,None]
  r=np.bincount(F.flatten(),w.flatten())/deg
  if max(r)-min(r)<1e-10:break
  H=((np.eye(4)-w[:,:,None]*w[:,None,:])/d[:,None,None]).flatten()
  M=sp.coo_matrix((H,(F.repeat(4,axis=1).flatten(),np.tile(F,(1,4)).flatten()))).tocsc()
  L=np.dot(p*deg,r)/np.dot(p,deg)
  dp=sla.spsolve(M[:-1,:-1],((L-r)*deg)[:-1])
  p[:-1]+=dp
  if min(p)<=0:break
 print(n,6*n*n,k,min(r),max(r),p[0],flush=True)
 return vs,p
def generate(n,den):
 from collections import defaultdict
 from math import isqrt
 faces=grid(n)
 def typ(v):return tuple(sorted(min(i,n-i) for i in v)[1:])
 vs,p=opt(n)
 P=dict(zip(vs,map(lambda x:round(x*10**12),p)))
 C=len(faces)
 nodes=sorted(set(v for f in faces for v in f))
 ids={v:i for i,v in enumerate(nodes)}
 R=len(nodes)
 links=[{} for _ in nodes]; back=[]; edge={}
 for j,f in enumerate(faces):
    axis=j//(2*n*n)
    if (axis+j//(n*n))%2:f=f[::-1]
    t=[P[typ(v)] for v in f]
    d=sum(x*x for x in t)
    for k,v in enumerate(f):
        i=ids[v]
        e=ids[f[(k+1)%4]]
        links[i][e]=(j,k,isqrt((t[k]*den)**2//d))
        edge[i,j]=e
        back.append((i,links[i][e][2]))
    assert sum(a*a for _,a in back[-4:])<=den**2
 adj=[[ ] for _ in nodes]
 for i,t in enumerate(links):
    for e,(j,k,w) in t.items():adj[i].append((links[e][i][0],j,e))
 # A corner at vertex i traverses faces in reverse order to its neighbor.
 cyc=[]
 for i,l in enumerate(adj):
    c=[l[0]]
    while c[-1][1]!=c[0][0]:c.append(next(x for x in l if x[0]==c[-1][1]))
    assert len(c)==len(l) in (3,4)
    cyc.append(c)
 tree={0:None};order=[0]
 for i in order:
    for e in links[i]:
        if e not in tree:tree[e]=i;order.append(e)
 change={(i,e):int(i<e) for i in order for e in links[i]}
 for i in order[:0:-1]:
    if sum(change[i,e] for e in links[i])%2:
        e=tree[i];change[i,e]^=1;change[e,i]^=1
 vals=[];m=3*den
 for i,c in enumerate(cyc):
    b=0;row=[]
    for j,h,e in c:
        l=next(k for k,z in enumerate(cyc[e]) if z[2]==i)
        _,k,w=links[i][edge[i,j]]
        row.append((j,b,k,w,e*4+l));b^=change[i,e]
    assert b==0
    if len(row)==3:row.append((row[0][0],0,0,0,4*i+3))
    m=min(m,sum(a[3] for a in row))
    vals.extend(row)
 def step(x):return x//4*4+(x+1)%4
 for x,(j,b,k,w,y) in enumerate(vals):
    assert vals[y][4]==x
    if w: assert back[4*j+k]==(x//4,w)
    if x==y:assert vals[step(x)][:2]==(j,b)
    else:
        assert j==vals[step(y)][0] and vals[y][0]==vals[step(x)][0]
        assert b^vals[step(x)][1]^vals[y][1]^vals[step(y)][1]==1
 print('rows,columns,lower',R,C,m,den,flush=True)
 assert R<2**20 and den<2**24
 return R,C,m,[j+(b<<20)+(k<<21)+(w<<23)+(y<<47) for j,b,k,w,y in vals],[i+(w<<20) for i,w in back]

def table(name,v,width):
 size=128
 def make(k,l):
    if l-k==1:
        return '0x%x'%sum(a<<(width*i) for i,a in enumerate(v[k*size:(k+1)*size]))
    mid=(l+k)//2
    return '(if t < %d then %s else %s)'%(mid,make(k,mid),make(mid,l))
 return 'def '+name+' (i : ℕ) : ℕ :=\n  let t := i / 128\n  let w := '+make(0,(len(v)+size-1)//size)+'\n  (w >>> ('+str(width)+' * (i % 128))) % 2^'+str(width)+'\n'
if __name__=='__main__':
 import sys
 n=int(sys.argv[1])
 R,C,m,a,b=generate(n,10000000)
 open('Tile.lean','w').write('import Verify\nnamespace Corner\n'+table('rt',a,69)+table('ct',b,44)+f'\ndef sample := decode {R-1} {C-1} rt ct\n'+f'def floorN : ℕ := {m}\nend Corner\n')

