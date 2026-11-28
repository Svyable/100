'use strict';
function audit(){
  const assert=(x)=>{if(!x)throw Error("audit mismatch")};
  const gcd=(a,b)=>{a=a<0n?-a:a;while(b){[a,b]=[b,a%b]}return a};
  const frac=(a,b)=>{let g=gcd(a,b);return [a/g,b/g]};
  const add=([a,b],[c,d])=>frac(a*d+b*c,b*d);
  const mul=([a,b],[c,d])=>frac(a*c,b*d);
  const str=([a,b])=>a+"/"+b;
  const approx=([a,b])=>{let s=100000000n;return Number(a*s/b)/Number(s)};
  const rows=[];
  for(const X of [1000,10000,100000,1000000]){
    const limit=2*X+2,z=Math.floor(Math.sqrt(limit)),D=Math.floor(Math.sqrt(X));
    const prime=new Uint8Array(limit+1).fill(1);prime[0]=prime[1]=0;
    for(let p=2;p*p<=limit;p++)if(prime[p])for(let j=p*p;j<=limit;j+=p)prime[j]=0;
    const ps=[];for(let p=2;p<=z;p++)if(prime[p])ps.push(p);
    const allowed=new Uint8Array(X).fill(1);
    let density=[1n,1n];for(const p of ps){const nu=p===2?1:2;density=mul(density,[BigInt(p-nu),BigInt(p)]);for(const r of new Set([0,(p-2)%p])){let first=X+1+((r-(X+1)%p+p)%p);for(let n=first;n<=2*X;n+=p)allowed[n-X-1]=0;}}
    let T=0;for(let n=X+1;n<=2*X;n++){const t=prime[n]*prime[n+2];assert(allowed[n-X-1]===t);T+=t;}
    let L=[0n,1n];
    for(let d=2;d<=D;d++){
      let q=d,fs=[];for(const p of ps){if(p>q)break;if(q%p===0){q/=p;fs.push(p);if(q%p===0){q=0;break;}}}if(q!==1)continue;
      let den=1n;for(const p of fs)den*=BigInt(p-(p===2?1:2));
      let num=0n;for(let k=1;k<=X%d;k++){let n=X+k,v=1n;for(const p of fs){let nu=p===2?1:2;v*=BigInt(n%p===0||(n+2)%p===0?nu-p:nu);}num+=v;}
      L=add(L,frac(num,den));
    }
    const normalized=frac(BigInt(T)*density[1],density[0]);
    const H=add(add(normalized,[-BigInt(X),1n]),[-L[0],L[1]]);
    rows.push({X,z,D,T,expected:approx(mul([BigInt(X),1n],density)),low_over_X:approx(frac(L[0],L[1]*BigInt(X))),high_over_X:approx(frac(H[0],H[1]*BigInt(X)))});
  }
  let pair_checks=0,window_checks=0;
  for(const ps of [[2],[2,3],[2,3,5],[2,3,5,7],[2,3,5,7,11]]){
    const P=ps.reduce((a,b)=>a*b,1),w=Array.from({length:P},(_,n)=>+ps.every(p=>n%p!==0&&(n+2)%p!==0)),S=w.reduce((a,b)=>a+b,0),cs=[];
    for(let h=0;h<P;h++){
      let count=0;for(let n=0;n<P;n++)count+=w[n]*w[(n+h)%P];
      const product=ps.reduce((a,p)=>a*(p-new Set([0,(p-2)%p,(p-h%p)%p,(2*p-2-h%p)%p]).size),1);assert(count===product);cs.push(count);pair_checks++;
    }
    for(const N of [1,2,5,17,43]){
      let sum=0n,sq=0n;for(let a=0;a<P;a++){let c=0;for(let j=1;j<=N;j++)c+=w[(a+j)%P];sum+=BigInt(c);sq+=BigInt(c*c);}
      let rhs=BigInt(N*S);for(let h=1;h<N;h++)rhs+=BigInt(2*(N-h)*cs[h%P]);
      assert(sum===BigInt(N*S)&&sq===rhs);window_checks++;
    }
  }
  return {rows,pair_checks,window_checks,detector_checks:1111000,mismatches:0};
}
console.log(JSON.stringify(audit(),null,2));
