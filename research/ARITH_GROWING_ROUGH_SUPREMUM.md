# Sharp growing-cutoff supremum for rough GL characteristic polynomials

Claim #427, X-ARITH-GROWING-ROUGH, scope SHA-256 4d561629dfc1f90499875f51ca21644af0b6359b641cdbd66731cc9217f58c30. Author proof, not independently accepted; historical novelty not established. Classical inputs: Gorodetsky–Rodgers, https://arxiv.org/abs/1909.03666 (GL mass and divisor convolution); Hansen–Schmutz, https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/how-random-is-the-characteristic-polynomial-of-a-random-matrix/7D3D4A733D5C757ED4113DEC48A8496E ; Arratia–Barbour–Tavare, https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/on-random-polynomials-over-finite-fields/C5D288400C9372AE29945121FF13F8E1 ; related smooth polynomial estimates https://arxiv.org/abs/2203.04657. No RH dependency.

## Statements

For q a prime power and n>=r>=2, let E_r mean that every irreducible factor has degree >=r. Let U_n be uniform on all monic degree-n polynomials, P_n the characteristic-polynomial law of uniform GL(n,q), and D(n,q,r)=TV(P_n|E_r,U_n|E_r). Conditioning on E_r removes polynomials divisible by x, so this agrees with earlier drafts' nonzero-constant uniform law. Degree zero has polynomial 1.

A. The proposed exact global maximum at n=2r is false: D(4,2,2)=3/52, D(5,2,2)=15/188 > 3/52. 

B. For r>=14 and all n>=r, q prime power, D(n,q,r)<=60/(r q^r).

C. Uniformly over q and integers 0<=l<r as r grows,
    
    r q^r D(2r+l,q,r)
      = 2 sum_(i=0)^l q^-i [1+O((l+1)/r+q^(-r/2))].

In particular for fixed l or l=o(r) this gives a relative asymptotic. 

D. Uniformly over prime powers q as r grows,

    sup_(n>=r) D(n,q,r)
      = 2q/[(q-1) r q^r] [1+O(log(r)/r)].

The constants in B,C,D are absolute. This settles the growing-cutoff supremum asymptotically, not the exact maximizing dimension at finite parameters.

## Proof

1. Let u_k=U_k(E_r), v_k=P_k(E_r), p_k=probability a uniform permutation of k letters has no cycle shorter than r. All three equal 1 at k=0 and 0 at 0<k<r. The cycle containing a fixed letter gives k p_k=sum_(j=r)^k p_(k-j), hence for k>=r,
    
    1/(2r-1)<=p_k<=1/r.

Induction: for r<=k<2r, p_k=1/k. For k>=2r, the sum is 1 plus k-2r+1 terms bounded by the two induction constants, giving the lower and upper bounds.

Let I_d count degree-d monic irreducibles. The elementary finite-field identity q^d=sum_(e|d)e I_e gives 0<=1/d-I_d/q^d<=2 q^(-d/2)/d. The ordinary generating functions for u_k and p_k are respectively

    U(z)=product_(d>=r)(1-(z/q)^d)^(-I_d),
    L(z)=exp(sum_(d>=r) z^d/d).

Write U=L exp(A), where A=sum_(d>=r)(I_d/q^d-1/d)z^d + sum_(d>=r,j>=2) I_d z^(dj)/(j q^(dj)).
In the absolutely summable coefficient norm, the first sum has norm at most 2 q^(-r/2)/(r(1-q^-1/2)); the second at most q^-r/[r(1-q^-r)(1-q^-1)]. Thus ||A||<=10 q^(-r/2)/r for q>=2,r>=2. For r>=14, ||exp(A)-1||<=20 q^(-r/2)/r. Since all p_k<=1 including p_0, coefficient convolution gives |u_k-p_k|<=20 q^(-r/2)/r for every k. For k>=r, u_k=p_k(1+O(q^(-r/2))) uniformly, and explicitly 1/(4r)<=u_k<=2/r when r>=14. No bound on k is needed.

2. The classical divisor identity is q^n P_n(f)=sum_(h|f)P_deg(h)(h). Summing over all rough monic f gives the exact convolution

    v_n=sum_(k=0)^n q^-k v_k u_(n-k).

The product of two monic polynomials is rough iff both are rough; this proves the formula by counting each divisor and quotient, including degree zero. Since probabilities <=1 and v_k=0 for 0<k<r, 0<=v_n-u_n<=q^-r/(1-q^-1)<=2q^-r. Thus for n>=r, v_n=p_n(1+O(q^(-r/2)+r q^-r)) uniformly and v_n<=3/r for r>=14.

On rough f, w(f)=q^n P_n(f)>=1, and its U_n-conditional mean is m=v_n/u_n. For the conditional laws, D=E[(m-w)_+]/m<= (m-1)/m<=m-1. For n<2r every rough f is irreducible and D=0. For n>=2r, use the convolution:
    
    m-1 = sum_(k=r)^(n-r) q^-k v_k u_(n-k)/u_n + q^-n v_n/u_n.

For r>=14 the sum is <=(24/r) sum_(k>=r)q^-k, and the terminal term <=12 q^-n. This proves B (r q^-r<=1). More sharply the uniform relative estimates above and the permutation bounds give v_k u_(n-k)/u_n <= (2r-1)/r^2 [1+O(q^(-r/2)+r q^-r)] and v_n/u_n=1+O(q^(-r/2)+r q^-r). Hence
    
    r q^r D(n,q,r)<= 2/(1-q^-1) [1+O(q^(-r/2)+r q^-r)]

uniformly in n>=r as r grows (the terminal term contributes O(r q^-r)). This is the sharp leading upper bound.

3. Near threshold, n=2r+l<3r. Every rough polynomial is irreducible or a product of two irreducibles with degrees d,e>=r, d+e=n, possibly equal. Let J=I_n and N be the rough polynomial count. Divide all mass weights by the common irreducible weight (1-q^-n)^-1; call the resulting weight W(f). For distinct factors, with a=q^-d and b=q^-e,

    W-1=(a+b-2ab)/[(1-a)(1-b)] = (a+b)[1+O(q^-r)].

For equal degrees d=e, put s=q^d. For a square the excess is 1/(s-1), for a product of distinct degree-d factors it is 2/(s-1). Their summed excess is exactly I_d^2/(s-1). For each d<e, the summed excess is I_d I_e (q^-d+q^-e)[1+O(q^-r)]. Combining these formulas as a sum over ordered degrees and using I_d=q^d/d [1+O(q^-d/2)], the total excess S=sum_f(W(f)-1) satisfies

    S/q^n = [1+O(q^(-r/2))] sum_(i=0)^l q^(-(r+i))/[(r+i)(r+l-i)].

All summands nonnegative; relative error uniform. The number of composite polynomials is <= q^n sum_(d=r)^(n-r)1/(2d(n-d)) + I_(n/2)/2 if n even (omit last term if odd). This follows from I_d<=q^d/d and equal-degree count I_d(I_d+1)/2. Thus N/q^n=(1/n)[1+O((l+1)/r+q^(-r/2))], and J/N=1+O((l+1)/r+q^(-r/2)). The conditional mean of W is 1+delta with delta=S/N. Since W>=1, and W=1 on all J irreducibles,

    (J/N) delta/(1+delta) <= D <= delta/(1+delta).

Here delta=O(q^-r/r) uniformly for 0<=l<r by the displayed positive sum and N>=J. Finally rn/[(r+i)(r+l-i)]=2[1+O(l/r)] uniformly in i. Substitution proves C, with relative error as stated (only asymptotically small for l=o(r)).

4. Choose l=ceil(log_2 r), which is <r for r>=3. The missing geometric tail has relative size q^(-(l+1))<=1/r. C gives the matching lower bound for the supremum with relative error O(log r/r). Step 2 gives the upper bound, proving D. All arguments use established finite-field counting, not unproved conjectures.

5. Exact counterexample A: for q=2,n=5,r=2 there are I_5=6 irreducibles and I_2 I_3=2 products of distinct irreducibles. In units of irreducible weight their likelihoods are 1 and (2^5-1)/[(2^2-1)(2^3-1)]=31/21. The total weight is 6+62/21=188/21; irreducibility probability difference is 6/8-126/188=15/188. Earlier threshold gives 3/52. The exact global maximum conjecture is falsified. 

## Actual local verification

Run python3 research/arith_growing_rough_check.py. The checker uses exact rational relative likelihood weights and enumerates all admissible factorization types in 2r<=n<3r, not matrices. Passed 2580 parameter cases: q in {2,3,4,5,7,8,9,16,31,101}, r=2..40, l=0..min(r,7)-1. Checks exact finite TV sandwich, positivity, conservative bound B for r>=14 and the two exact binary counterexamples. Additionally prints scaled values along l=ceil(log2 r) up to r=128 for q=2,3,5; these are illustrations, not proof. For q=2 and r=128 the scaled discrepancy is approximately 3.447762, consistent with limit 4. No test proves the analytic estimates or covers n>=3r.

## Audit and gates

Reopened #424/#426 proof texts. The fixed-cutoff weighted generating-function argument and threshold calculation are consistent with the present proof; not independent review. Earlier asymptotics are distinct regimes, not contradicted. Exact finite maximizing dimension, second-order expansion and other groups remain unresolved; no claim to prove false or unspecified candidates. Prior-art search located related random-polynomial and random-matrix works, not proof of historical priority. Git ls-remote failed DNS; no local Lean binary. Full repository regeneration, outcomes integration, CI and independent review outstanding. Draft only; do not promote solved/novelty status.
