# Second-order extremal asymptotics for rough GL characteristic polynomials

Claim #429; X-ARITH-SECOND-ORDER; SHA-256 fad9dd3dbc8e26bf24b9f1a6799802269ddf86160781b3631826b1457c4eed78.
Author-derived paper proof; novelty and independent verification pending. Follow-on to #428, with classical inputs repeated. No RH or GRH assumption.

## Statement

Fix a prime power q. Let D(n,q,r) be the total variation distance between the characteristic polynomial of a uniform GL(n,q) matrix and a uniform monic polynomial, both conditioned to have no irreducible factor of degree <r, for n>=r>=2. Let M(q,r)=sup_n D(n,q,r). Then as r tends to infinity,

    M(q,r) = [2q/((q-1) r q^r)] * [1 - (5/2) log_q(r)/r + O_q(1/r)].

For all sufficiently large r depending on q, the supremum is attained, and every maximizing n satisfies

    n=2r+log_q(r)+O_q(1).

More precisely, put L(l)=q^(-l-1)+(5l/2+2)/r for nonnegative integer l. Then

    (q-1)r q^r M(q,r)/(2q)
       = 1 - min_(l>=0) L(l) + O_q((log r)^2/r^2).

The minimum of L is attained at the first nonnegative integer l for which (1-1/q)q^(-l-1)<=5/(2r); ties possible. This last statement describes the approximating discrete optimization, not an exact formula for the maximizing matrix dimension at finite r.

## Prior art

Classical inputs: Hansen–Schmutz, How random is the characteristic polynomial of a random matrix? (1993), https://researchdiscovery.drexel.edu/esploro/outputs/journalArticle/How-random-is-the-characteristic-polynomial/991021864178204721 ; Gorodetsky–Rodgers, Traces of powers of matrices over finite fields, https://arxiv.org/abs/1909.03666 (GL mass and divisor convolution); Arratia–Barbour–Tavare, On random polynomials over finite fields, https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/on-random-polynomials-over-finite-fields/C5D288400C9372AE29945121FF13F8E1. Related work on high traces https://doi.org/10.1112/blms.13057 and matrix Landau theorem https://www.sciencedirect.com/science/article/abs/pii/S0024379522003275. Targeted search did not establish priority of the exact conditional extremal statement. These results are logically independent of Alpöge's formally checked RH proof and Dirichlet GRH; no claim of comparable importance or historical novelty.

## Proof

1. Write u_j and v_j for the unconditioned roughness probabilities of uniform monic polynomials and uniform GL characteristic polynomials of degree j, respectively. Both equal 1 at j=0 and 0 for 0<j<r. Let p_j be the probability a uniform permutation of j letters has every cycle length >=r, with the same initial values. The elementary recurrence j p_j=sum_(k=r)^j p_(j-k) implies 1/(2r-1)<=p_j<=1/r for j>=r by induction (base r<=j<2r gives 1/j).

Let I_d count monic irreducibles of degree d; q^d=sum_(e|d)e I_e gives I_d/q^d=1/d+O(q^(-d/2)/d), uniformly. The generating functions U(z)=product_(d>=r)(1-(z/q)^d)^(-I_d) and P(z)=exp(sum_(d>=r)z^d/d) satisfy U=P exp(A), where
    A=sum_(d>=r)(I_d/q^d-1/d)z^d
      +sum_(d>=r,j>=2) I_d z^(dj)/(j q^(dj)).
In the absolutely summable coefficient norm ||A||_1=O_q(q^(-r/2)/r), by geometric summation. Therefore ||exp(A)-1||_1 has the same bound and, since p_j<=1, |u_j-p_j|=O_q(q^(-r/2)/r) uniformly in j. For j>=r this is relative O_q(q^(-r/2)). The classical divisor convolution gives v_j=sum_(k=0)^j q^-k v_k u_(j-k), so 0<=v_j-u_j<=q^-r/(1-1/q); hence v_j=p_j(1+O_q(q^(-r/2)+r q^-r)) uniformly j>=r. Abbreviate this relative error by O_q(epsilon), where epsilon=q^(-r/2)+r q^-r.

2. Exclude dimensions n>=3r by a fixed gap in the scaled discrepancy. For all large r, p_j<=0.9/r for j>=2r. Indeed for 2r<=j<3r, j p_j=1+sum_(k=r)^(j-r)1/k<=1+log 2+1/r<1.8, and j>=2r. For j>=3r, induction bounds j p_j<=1+sum_(k=r)^(2r-1)1/k+(j-3r+1)*0.9/r<=0.9 j/r. Also p_j=1/j for r<=j<2r. Thus p_j<=0.9/r whenever j>=2r-ceil(log_q r), for all large r. By the GL divisor identity, the likelihood w(f)=q^n P_GL(f)>=1 on rough f and has conditional mean m=v_n/u_n, so D<=m-1. For n>=3r, the exact convolution gives

    m-1 = sum_(k=r)^(n-r) q^-k v_k u_(n-k)/u_n + q^-n v_n/u_n.

Put H=ceil(log_q r). For k<=r+H, p_k<=1/r, p_(n-k)<=0.9/r, p_n>=1/(2r-1). The corresponding ratio is <=(1.8/r)(1+O_q(epsilon)). For the remaining k it is <=(2/r)(1+O_q(epsilon)). The terminal term is negligible after multiplying by r q^r. Consequently uniformly n>=3r,

    r q^r D <= 1.8/(1-1/q)+o_q(1).

Step 3 constructs a near-threshold value approaching 2/(1-1/q), so this excludes every n>=3r. Below 2r, D=0 exactly because all rough polynomials are irreducible.

3. Put n=2r+l with 0<=l<r. All rough polynomials have either one or two irreducible factors. Write J=I_n and N for their total number. Divide likelihoods by the irreducible likelihood (1-q^-n)^-1 and call the resulting weights W. For distinct factors of degrees d,e the excess W-1=(q^-d+q^-e-2q^(-d-e))/[(1-q^-d)(1-q^-e)]. For equal degree d the square excess is 1/(q^d-1) and distinct-pair excess is 2/(q^d-1); their total excess is I_d^2/(q^d-1). Counting the classes using I_d=q^d/d(1+O(q^-d/2)) yields, uniformly l<r,

    B=sum_(i=0)^l 1/(r+i),
    N/q^n=(1+B)/n * (1+O(q^-r/2)),
    J/N=(1+B)^(-1)*(1+O(q^-r/2)),
    sum_f(W(f)-1)/q^n
       =q^-r sum_(i=0)^l q^-i/[(r+i)(r+l-i)] * (1+O(q^-r/2)).

For the count formula, the two-factor contribution is 1/2 sum_(i=0)^l 1/[(r+i)(r+l-i)] plus a relative exponentially small error, including the equal-degree square correction. Multiplying by n converts this sum to B by partial fractions. For the excess formula, sum the two terms q^-d and q^-e over unordered distinct degree pairs, then include the exact equal-degree expression. All terms are nonnegative, so the errors are relative uniformly.

Write delta=sum(W-1)/N, S_l=sum_(i=0)^l q^-i, S=1/(1-1/q). Since W>=1, D<=delta. The product (r+i)(r+l-i)>=r(r+l), and B>=(l+1)/(r+l), giving the uniform bound

    r q^r D <= S_l (2r+l)/(r+2l+1) * (1+O(q^-r/2)).

For l<=1.9 log_q r every nonirreducible W-1>=q^(-r-l/2), whereas delta=O_q(q^-r/r), so eventually every composite weight strictly exceeds the mean 1+delta. The exact maximizing signed event is then irreducibility: D=(J/N)delta/(1+delta). Substitution and expansion, using (r+i)(r+l-i)=r^2+rl+i(l-i), gives uniformly on this logarithmic window

    r q^r D = 2 S_l [1-(5l/2+2)/r+O_q((log r)^2/r^2)].

In particular l=floor(log_q r) achieves 2S[1-(5/2)log_q r/r+O_q(1/r)], proving the lower bound and excluding n>=3r by step 2. For 1.9 log_q r<l<r, the uniform upper bound above divided by 2S is <=1-(3l+2)/(2(r+2l+1))+O(q^-r/2). This penalty increases with l and at the lower endpoint is (2.85+o(1))log_q r/r, strictly larger than the constructed penalty. Thus all maximizing dimensions lie in the logarithmic window, and the supremum is a finite maximum for sufficiently large r.

4. Within the window, write t=q^(-l-1) and b=5l/2+2. The exact asymptotic from step 3 divided by 2S is (1-t)(1-b/r+O_q((log r)^2/r^2)). Comparing any maximizer with l=floor(log_q r) first gives t=O_q(log r/r), since b>=0. Hence at a maximizer the cross term tb/r=O_q((log r)^2/r^2). Its normalized discrepancy is 1-L(l)+O_q((log r)^2/r^2). If h=l-log_q r, then

    r L(l)=(5/2)log_q r+2+q^(-h-1)+(5/2)h.

The last two terms tend to positive infinity as h tends to either infinity or negative infinity. Comparing to l=floor(log_q r) therefore bounds h=O_q(1) at every maximizer. A minimizer of L also has bounded h by the same comparison, and lies within the logarithmic window for large r. Its normalized discrepancy has the same error expansion. Comparing the two yields the claimed discrete minimum formula and the logarithmic second-order coefficient. The difference L(l+1)-L(l)=5/(2r)-(1-1/q)q^(-l-1) is increasing in l, giving the stated minimizer rule. QED.

## Executed evidence and limitations

Run python3 research/arith_second_order_check.py. Actual local run completed 280 exact rational near-threshold profiles, covering all 0<=l<r for r in {8,16,32}, q in {2,3,4,5,11}. The code computes TV from the three/equal-degree and distinct-degree classes without assuming irreducibility optimal; it checks the signed-event identity when applicable and the two exact binary counterexamples. It reports the finite near-band maximizing offset and the discrete-loss minimizing offset, which need not coincide at small r. For q=2 the observed near-band maximizing offsets for r=8,16,32 are 1,2,3 versus approximating offsets 0,1,2. These are finite tests, not verification of all-n exclusion or of asymptotic error constants. An initial extended sweep including r=64,128 timed out before completing; it is not counted in the 280 cases. No Lean or full repo CI/regen was run; independent review, historical novelty, ledger integration and repository gates outstanding. No solved status change and no external submissions.
