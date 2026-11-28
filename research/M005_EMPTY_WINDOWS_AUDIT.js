'use strict';
function audit(){
 const cases=[];let checked=0;
 const choose=(n,k)=>{let v=1n;for(let i=1;i<=k;i++)v=v*BigInt(n-i+1)/BigInt(i);return v};
 for(const [m,ps] of [[1,[]],[1,[11]],[1,[11,13]],[2,[17]],[2,[17,19]],[2,[17,19,23]],[3,[23,29]],[3,[23,29,31]]]){
 const N=6*m,Q=ps.reduce((a,p)=>a*p,6);let actual=0;
 for(let a=0;a<Q;a++){let any=false;for(let j=1;j<=N;j++){const n=a+j;if(n%6!==5)continue;if(ps.every(p=>n%p!==0&&(n+2)%p!==0)){any=true;break;}}if(!any)actual++;}
 let predicted=0n;for(let j=0;j<=m;j++)predicted+=(j%2?-1n:1n)*choose(m,j)*ps.reduce((a,p)=>a*BigInt(p-2*j),6n);
 if(BigInt(actual)!==predicted)throw Error("mismatch");checked+=Q;cases.push({N,primes:ps,Q,empty:actual});
 }return {cases,translations_checked:checked,mismatches:0};
}
console.log(JSON.stringify(audit(),null,2));
