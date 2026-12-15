# Uniform conditional total-variation asymptotic for rough GL characteristic polynomials

Claim #423, X-ARITH-ROUGH-ASYMPTOTIC, digest 10663e210164a7eed6bd3e7e432090d21c6ca2c4c188f0073aaa8c642368db56.
Status: author-derived candidate; novelty not assessed to publication standard, independent review and Lean pending. Separate from draft #422; uses the classical input directly.

## Prior art and scope

Hansen–Schmutz, 1993, https://researchdiscovery.drexel.edu/esploro/outputs/journalArticle/How-random-is-the-characteristic-polynomial-of-a-random-matrix/991021864178204721, establish randomness except small factors. Arratia–Barbour–Tavare, 1993, https://www.columbia.edu/cu/simontavare/STpapers-pdf/ABT93.pdf (Thm 5.5) compare factor degrees to permutation cycles in TV. Gorodetsky–Rodgers, https://arxiv.org/abs/1909.03666, give the classical GL mass and divisor convolution. Cheong–Lee–Nam–Yu, https://arxiv.org/abs/2005.07846, study factor-count asymptotics. See also https://www.sciencedirect.com/science/article/pii/S0196677402002079 for rough/smooth polynomial counts and https://doi.org/10.1112/blms.13057 for high traces. Focused searches for conditional rough characteristic-polynomial TV leading coefficient did not locate this exact statement; this is not an exhaustive novelty audit. No RH consequence.

## Theorem (candidate)

Fix integer r>=2. For any prime power q and n>=r let E_r be monic degree-n polynomials with all irreducible factors of degree >=r. Let P_n be charpoly law of uniform GL(n,q) and Q_n uniform on monic degree-n polynomials of nonzero constant term. Set p(n,r)=probability a uniform permutation on n letters has no cycle shorter than r, p(0,r)=1. As q grows through prime powers, uniformly in n>=r,

    TV(P_n|E_r,Q_n|E_r) = q^(-r) C(n,r) + O_r(q^(-r-1)),
    C(n,r) = p(n-r,r) p(n,r+1)/(r p(n,r)^2).

Moreover the event E_(r+1) achieves the leading discrepancy:

    Q_n(E_(r+1)|E_r)-P_n(E_(r+1)|E_r)
       = q^(-r) C(n,r)+O_r(q^(-r-1)).

As n tends to infinity C(n,r) -> e^(-1/r)/r, so the rescaled TV converges to that constant along every joint sequence n,q -> infinity with fixed r. For r<=n<2r the two conditional laws are exactly identical. No uniformity in r is claimed.

## Proof

1. Let U_n be uniform on all monic degree-n polynomials (including those divisible by x). On E_r with r>=2 the conditional laws U_n and Q_n coincide. Classical GL mass/divisor convolution (Gorodetsky–Rodgers, Lemma 3.7) gives the unnormalized likelihood w(f)=q^n P_n(f)=sum_(h|f) P_deg(h)(h), with P_0(1)=1. For f in E_r, only h=1 and irreducible degree-r divisors can have degree <=r. With A(f) the number of DISTINCT degree-r irreducible divisors,

    w(f)=1+A(f)/(q^r-1)+R(f), R(f)>=0.

For a fixed monic h of degree k<=n, U_n(h|f)=q^(-k). Summing over degrees >=r+1 and using sum_h P_k(h)=1 gives E_(U_n)[1_Er R] <= q^(-r-1)/(1-1/q). Denote E_(U_n|Er) by E, m=Ew, mu=EA. TV= E|w-m|/(2m), hence

    |TV - E|A-mu|/[2m(q^r-1)]| <= ER/m.

This follows from reverse triangle inequality and E|R-ER|<=2ER.

2. Uniform weighted approximation of the joint subprobability law of E_r and A. Let I_d(q) count monic irreducibles of degree d; q^d=sum_(j|d) j I_j. Its bivariate generating function (z counts degree normalized by q, u marks distinct degree-r factors) is

    sum_n z^n E_(U_n)[1_Er u^A]
      = H_q(z,u)/(1-z),
    H_q = product_(d<r) (1-(z/q)^d)^I_d
          * (1+(u-1)(z/q)^r)^I_r.

For permutations, let B count r-cycles; then

    sum_n z^n E_perm[1_no_short_cycles u^B]
      = H_inf(z,u)/(1-z),
    H_inf = exp(-sum_(d<r) z^d/d + (u-1)z^r/r).

Use the absolutely summable coefficient norm ||F||=sum_(i,j)|[z^i u^j]F| 2^j. It is submultiplicative, ||u-1||=3, and ||z||=1. For q>=3 the logarithmic series defining log H_q converge in this norm. The first terms of log H_q differ from log H_inf by O_r(1/q): I_1=q exactly and I_d/q^d=1/d+O_d(q^(-d/2)) for d>=2 by the divisor formula. The higher logarithmic terms have norm at most O_r(sum_(d<=r) I_d q^(-2d))=O_r(1/q), using ||u-1||=3 for the marked term. Thus ||log H_q-log H_inf||=O_r(1/q), their norms are O_r(1), and the exponential series gives ||H_q-H_inf||=O_r(1/q). Multiplication by (1-z)^(-1) takes partial sums of z coefficients: for every n the weighted l1 difference in u is bounded by the same norm. This proves uniform-in-n O_r(1/q) approximation of the joint subprobabilities, with first-moment control since j<=2^j.

3. The permutation cycle containing a fixed letter has uniform length on 1..n; deleting it gives recurrence p(n,r)=(1/n) sum_(j=r)^n p(n-j,r). For n>=r one has

    1/(2r-1) <= p(n,r) <= 1/r.

Base r<=n<2r: p=1/n. For n>=2r, the numerator is 1+sum_(k=r)^(n-r) p(k,r), a sum of n-2r+1 terms besides 1; substituting the inductive lower/upper bounds proves the claims. By step 2, U_n(E_r)>=1/[2(2r-1)] for q sufficiently large depending only on r. Normalizing the two subprobability laws therefore preserves uniform O_r(1/q) weighted l1 error. Their conditional first moments and centered absolute deviations differ by O_r(1/q): for distributions a,b on nonnegative integers with means mu_a,mu_b, |E_a|X-mu_a|-E_b|X-mu_b|| <= |mu_a-mu_b|+sum_j |a_j-b_j|(j+mu_b). The weighted bound controls both terms; moments are uniformly bounded since ||H_inf|| is finite.

4. By the remainder estimate, ER=O_r(q^(-r-1)), and m=1+O_r(q^(-r)). Insert into step 1 and replace centered absolute deviation by the permutation one, obtaining TV=q^(-r) E_perm(|B-EB| | no short cycles)/2 + O_r(q^(-r-1)). A marked r-cycle contributes expected count beta=p(n-r,r)/(r p(n,r)) (choose its letters, cyclic order, and a rough permutation of remaining letters). Its conditional probability of count zero is zeta=p(n,r+1)/p(n,r). For n=r, beta=1; for r<n<2r, beta=0; for n>=2r, beta <= (2r-1)/r^2 <=1 by step 3. A nonnegative integer variable with mean beta<=1 has E|B-beta|/2=E[(beta-B)_+]=beta Pr(B=0). This proves the coefficient formula.

5. For the event A=0, exact signed probability difference is

    Q_n(A=0|E_r)-P_n(A=0|E_r)
      = [mu Pr(A=0)/(q^r-1) + ER Pr(A=0) - E(R 1_(A=0))]/m.

Step 2 and the remainder estimate yield the same leading coefficient. Since A=0 on E_r iff E_(r+1), the claimed asymptotic distinguishing event follows.

6. The generating function for p(n,r) is (1-z)^(-1) exp(-sum_(d<r) z^d/d). The exponential has absolutely summable coefficients at z=1, so p(n,r) converges to exp(-sum_(d<r) 1/d). The limit of C is therefore e^(-1/r)/r. Uniformity of the previous error gives the joint limit. In the range r<=n<2r every element of E_r is irreducible and the classical mass is constant, giving exact equality. QED (author proof, not independently checked).

## Exact computational checks

Run python3 research/arith_rough_tv_check.py. The program enumerates multiplicity partitions for each degree, counts assignments of distinct irreducibles with binomial/multinomial factors, and evaluates exact Fraction weights and TV. It checks the finite explicit remainder bound from step 1, exact equality for n<2r and permutation mean bounds, not the entire uniform analytic proof. 288 cases r=2..4, n=r..18, q in {2,3,5,11,31,101} passed locally. The maximum observed q*abs(q^r TV-C) is approximately 0.42735042735, not a certified global constant.

    r,n   C (approx)  q=5       q=31      q=101 (scaled TV)
    2,4   0.444444    0.36439607 0.43415346 0.44143929
    2,8   0.303116    0.27731106 0.29884513 0.30179366
    2,16  0.303265    0.27528033 0.29841497 0.30176775
    3,9   0.240329    0.22237913 0.23810146 0.23969221
    4,16  0.194176    0.19212394 0.19403947 0.19416450

Negative control: q=2,n=4,r=2 gives TV=3/52, so extending exact equality to n=2r is false. The computed permutation coefficient at n=4,r=2 is 4/9.

## Limitations and gates

Historical novelty remains open. The proof uses the known GL divisor convolution, not an original RH lemma. No Lean build, full project regeneration, ledger integration, or independent mathematical review performed. Keep as draft until repository gates are met. No new theorem is counted in Project 100 yield; no upstream issue/PR sent. Next research task: extract explicit error constants, investigate growing r, compare the exact leading coefficient with full text of the closest 1993 and recent work, and test extension to other classical groups (not automatic).
