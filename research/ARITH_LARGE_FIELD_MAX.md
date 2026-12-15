# Sharp large-field maximum for rough characteristic-polynomial discrepancy

Claim #431, X-ARITH-LARGE-FIELD-MAX, scope SHA-256 b16dfc8623263063e9ddabf79ed392d2a63b867ce5335d9b1c09b85b80a8b1dd.
Author-derived unconditional paper proof; historical novelty not established; independent review pending. Uses classical inputs, not RH/GRH. Follow-on to #424 and #428, with the relevant uniform approximation proved below.

## Statements

Let q be a prime power, n>=r>=2 integers. Define E_r to be the monic polynomials with no irreducible factor of degree <r. D(n,q,r) is TV between the characteristic polynomial of uniform GL(n,q) and uniform monic degree-n polynomials, both conditioned on E_r. Conditioning excludes x. Let p(n,r) be the probability a uniform permutation on n letters has no cycle of length <r; p(0,r)=1, p(n,r)=0 for 0<n<r. Write

    C(n,r)=p(n-r,r)p(n,r+1)/(r p(n,r)^2).
    A(r)=2r/(r+1)^2.
    B(2)=675/1936, B(3)=19/56,
    B(r)=max(2(r-1)/(r+1)^2, 2(2r-1)/(r(3r-1))) for r>=4.

Theorem A: C(2r,r)=A(r), while C(n,r)<=B(r)<A(r) for every n>=r other than 2r. In fact A(r)-B(r)>=1/(40r^2).

Theorem B: For all q>=1200r^2 and n>=r,

    |q^r D(n,q,r)-C(n,r)| <= 13000r^3/q.

Consequently, for every prime power q>=2,000,000 r^5, the unique global maximizing dimension is n=2r. The sufficient threshold is conservative, not necessary or optimal. This corrects the false unrestricted maximum conjecture (q=2,r=2,n=5 beats n=4) and complements the fixed-field growing-cutoff result #430. The theorem includes arbitrarily large n.

## Proof of A

Suppress r in p(n,r). Deleting the cycle through a fixed letter gives

    n p_n = sum_(k=0)^(n-r) p_k,
    n p_n=(n-1)p_(n-1)+p_(n-r)  (n>r).

Induction in the first recurrence gives 1/(2r-1)<=p_n<=1/r for n>=r: for r<=n<2r, p_n=1/n; for n>=2r the sum consists of 1 and n-2r+1 terms bounded by the two induction constants. For 2r<=n<3r the sum is exactly 1+sum_(k=r)^(n-r) 1/k, hence

    p_n <= (n-r+1)/(rn) <= 2/(3r-1).

The second recurrence is a convex combination for n>=3r of values with indices >=2r, so this upper bound holds for all n>=2r. More generally the minimum and maximum over n>=2r occur in the finite interval [2r,3r-1] (not necessarily uniquely).

Given the roughness event, let B be the number of r-cycles. Its mean beta=p(n-r,r)/(r p(n,r)) follows by marking a cycle; its zero probability zeta=p(n,r+1)/p(n,r). Then C=beta*zeta. Below 2r, C=0. At 2r the only possible types are one 2r-cycle or two r-cycles; their probabilities are 1/(2r) and 1/(2r^2). Thus beta=2/(r+1), zeta=r/(r+1), giving A(r).

For 2r<n<3r, B is Bernoulli, so C=beta(1-beta). Write n=2r+l, 1<=l<r. Then

    beta=(2r+l)/(r(r+l)(1+sum_(k=r)^(r+l)1/k)) <= 2/(r+1).

For r>=3, beta<=1/2 and monotonicity of x(1-x) on [0,1/2] yields C<=2(r-1)/(r+1)^2. For r=2 use C<=1/4.

For n>=3r, beta<=2(2r-1)/(r(3r-1)) by the upper bound above and the general lower bound. For r>=4 this is strictly less than A(r), since their difference is

    2(r^3-4r^2+1)/(r(3r-1)(r+1)^2)>0.

At r=3 the convex-combination bound from n=6,7,8 gives 2/9<=p(n,3)<=19/84 for n>=6; therefore beta<=19/56 for n>=9. At r=2 the values at n=4,5 give 11/30<=p(n,2)<=3/8 for n>=4. For n>=6, beta<=45/88 and zeta<= (1/4)/(11/30)=15/22 by the r=3 upper bound 2/(3r-1). Their product is <=675/1936. All B(r) bounds follow. For r=2,3,4 the claimed gap >=1/(40r^2) is direct (gaps 1669/17424, 1/28, 1/550). For r>=5, the near-band gap is 2/(r+1)^2 and the tail gap is >=2/[3(r+1)^2] from r^3-4r^2+1>=r^2 and 3r-1<=3r; both exceed 1/(40r^2).

## Proof of B (explicit uniform error)

Let U_n denote uniform on all monic polynomials. Let a_j be the subprobability U_n(E_r and exactly j DISTINCT degree-r factors), b_j the analogous permutation probability with j r-cycles. Write u=sum a_j, p=sum b_j. Let I_d count monic irreducibles. The generating functions of these joint subprobabilities (degree z, count y) are H_q/(1-z), H_inf/(1-z), with

    H_q=product_(d<r)(1-z^d/q^d)^I_d * (1+(y-1)z^r/q^r)^I_r,
    H_inf=exp(-sum_(d<r) z^d/d +(y-1)z^r/r).

Use the submultiplicative coefficient norm ||F||=sum_(i,j) |[z^i y^j]F| 2^j. In particular ||y-1||=3. Standard counting q^d=sum_(e|d)e I_e gives I_1=q and 0<=1/d-I_d/q^d<=2q^(-d/2)/d for d>=2 (bound proper divisors by a geometric sum up to floor(d/2)).

For q>=12, all logarithm series converge absolutely in this norm. The first-order unmarked error is <=q^-1/(1-q^-1/2), the marked error <=3/q. The higher unmarked terms are bounded by q/(q-1)^2; the marked higher terms by (9/r)q^-r/(1-3q^-r). These four estimates together give ||log H_q-log H_inf||<=12/q. Also ||log H_inf||<=log r+2.5. Thus ||H_q-H_inf||<=e^2.5 r (exp(12/q)-1)<=300r/q, using exp(x)-1<=2x for 0<=x<=1. Taking the coefficient after multiplication by (1-z)^(-1) is partial summation, so

    sum_j 2^j |a_j-b_j| <= e0=300r/q

uniformly in n. For q>=1200r^2, e0<=1/(4r)<=p/2, so u>=1/(4r). The conditional permutation norm sum 2^j b_j/p<=4r: the marked factorial moment E[binom(B,j);E_r]=p(n-jr,r)/(r^j j!) when jr<=n (zero otherwise); sum over j bounds E[2^B;E_r]<=exp(1/r), then divide by p>=1/(2r-1). Normalizing both laws gives

    sum_j 2^j |a_j/u-b_j/p| <= (1+4r)e0/u <=6000r^3/q.

The conditional permutation mean beta<=1: at n=r it is 1, for r<n<2r it is zero, and for n>=2r the basic p bounds give beta<=(2r-1)/r^2<=1. Therefore half its mean absolute deviation equals beta Pr(B=0)=C. The half mean absolute deviations of the two conditional count laws differ by at most their weighted norm distance: the mean difference is at most the weighted norm; the remaining change is bounded by sum |a/u-b/p|(j+beta), using j+1<=2^j. This proves the claim after dividing by 2.

By the classical GL divisor identity (Gorodetsky–Rodgers Lemma 3.7), on E_r the unnormalized likelihood is w(f)=q^n P_n(f)=sum_(h|f)P_deg(h)(h)=1+X/(q^r-1)+R, where X is the distinct degree-r factor count and R>=0 sums degrees >=r+1. For fixed monic h of degree k<=n, U_n(h|f)=q^-k. Summing P_k over h gives unconditional E[1_Er R]<=q^(-r-1)/(1-q^-1). Thus the conditional E R<=8r q^(-r-1). Similarly E X<= (I_r q^-r)/u<=4. The conditional mean m=E w satisfies 1<=m<=1+8q^-r+8r q^(-r-1). The conditional TV is E|w-m|/(2m). By reverse triangle inequality and E|R-E R|<=2 E R,

    |q^r D - [q^r/((q^r-1)m)] E|X-E X|/2| <=8r/q.

The bracket factor is <=2 and differs from 1 by <=18q^-r+16r q^(-r-1) (use 1/(q^r-1)<=2q^-r and m>=1). Since C<=1, comparing to the permutation half deviation proves

    |q^r D-C| <=12000r^3/q+18q^-r+16r q^(-r-1)+8r/q
               <=13000r^3/q.

For q>=2,000,000r^5, this error at two different dimensions totals <=0.013/r^2<1/(40r^2). The strict coefficient gap in A therefore transfers to D for every n other than 2r. QED.

## Evidence and boundaries

Actual local command: python3 research/arith_large_field_check.py. Exact Fraction recurrence checks: 6240 pairs r=2..40, n=r..180; compared to the direct sum recurrence, checked the coefficient cap and gap at every dimension and equality at 2r. Independent literal enumeration within the same author-run of all 46232 permutations of sizes 2..8 compared rough probabilities with the recurrence. Negative control records the previously derived exact finite-field threshold counterexample 15/188>3/52. Output:
    exact coefficient cases: 6240 permutations enumerated: 46232
    2 4/9 675/1936 1669/17424
    3 3/8 19/56 1/28
    4 8/25 7/22 1/550
    5 5/18 9/35 13/630
    10 20/121 18/121 2/121
    40 80/1681 78/1681 2/1681
The tests do not verify the infinite analytic norm argument or simulate fields at the enormous sufficient threshold.

Prior art: Hansen–Schmutz, https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/how-random-is-the-characteristic-polynomial-of-a-random-matrix/7D3D4A733D5C757ED4113DEC48A8496E ; Gorodetsky–Rodgers, https://arxiv.org/abs/1909.03666 ; Permutations without long or short cycles, https://www.sciencedirect.com/science/article/abs/pii/S1571065315000694 ; related smooth polynomial work https://arxiv.org/abs/2203.04657. Targeted search did not establish priority of these specific extremal statements; historical novelty remains unassessed. No Lean binary, git ls-remote failed DNS; full regeneration, outcome-ledger integration and CI not performed locally. Draft only; no independent review or solved-state promotion. Next: sharpen the explicit crossover threshold and characterize the mixed regime.
