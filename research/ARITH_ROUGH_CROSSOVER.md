# Eventual sharp linear crossover for rough characteristic-polynomial TV

Claim #433; scope SHA-256 312d8917eb9dd5701dff615534eba6e358201e3f02e109e72fc82bc0733a7e54. Author-side proof, historical novelty and independent verification pending. No RH/GRH dependence.

## Theorem

Let D(n,q,r) denote TV between a uniform GL(n,q) characteristic polynomial and a uniform monic polynomial, both conditioned to have no irreducible factor of degree <r (r>=2, n>=r). Let T(r)=floor((10r+9)/25). There exists an absolute r0 such that, for every integer r>=r0 and every prime power q, n=2r is the unique global maximizer iff q>T(r). If q<=T(r), n=2r+1 strictly beats 2r. Moreover for every fixed c>0 and all sufficiently large r depending on c, if q>=cr the unique maximizing dimension is 2r or 2r+1 according to the same criterion. No effective r0 or assertion of the maximizing dimension for q=o(r) is made.

## Proof

Classical inputs: GL mass formula w(f)=q^n P_n(f)=product_(g^m||f) product_(j=1)^m (1-q^(-j deg g))^-1 and divisor identity w(f)=sum_(h|f) P_deg(h)(h), with P_0(1)=1 (Gorodetsky–Rodgers, https://arxiv.org/abs/1909.03666, Lemma 3.7). Irreducible counts I_d satisfy q^d=sum_(e|d)e I_e and I_d/q^d=(1/d)(1+O(q^-d/2)) with absolute constant by bounding proper divisors by a geometric sum. These classical inputs are not new. All errors below are absolute unless marked c.

### 1. Exclude n>=3r in the mixed regime

Write u_j, v_j and p_j for the roughness probabilities of uniform monic polynomials, GL characteristic polynomials and uniform permutations with no cycles shorter than r. All equal 1 at j=0 and 0 for 0<j<r. Permutation recurrence j p_j=sum_(k=0)^(j-r)p_k implies 1/(2r-1)<=p_j<=1/r for j>=r by induction; p_j=1/j for r<=j<2r. For 2r<=j<3r, p_j<=(j-r+1)/(r j)<=2/(3r-1). The recurrence j p_j=(j-1)p_(j-1)+p_(j-r) extends this sharper upper bound to every j>=2r.

The generating functions for u_j and p_j are product_(d>=r)(1-z^d/q^d)^(-I_d) and exp(sum_(d>=r) z^d/d). Their quotient is exp(A), where A=sum_(d>=r)(I_d/q^d-1/d)z^d + sum_(d>=r,k>=2) I_d z^(dk)/(k q^(dk)). Its absolute coefficient norm is O(q^-r/2/r) by geometric summation uniformly q>=2. Thus ||exp(A)-1||_1 has that bound, and coefficient convolution with p_j<=1 gives u_j=p_j+O(q^-r/2/r) uniformly j. Summing the divisor identity gives v_j=sum_(k=0)^j q^-k v_k u_(j-k), hence 0<=v_j-u_j<=2q^-r. For j>=r both u_j and v_j are p_j times 1+O(epsilon), epsilon=q^-r/2+r q^-r.

On the rough event w>=1 and its uniform conditional mean m=v_n/u_n, so D<=m-1. For n>=3r,
    m-1=sum_(k=r)^(n-r) q^-k v_k u_(n-k)/u_n + q^-n v_n/u_n.
For k=r the ratio is <=2(2r-1)/(r(3r-1)) times 1+O(epsilon); for k>r it is <=(2r-1)/r^2 times 1+O(epsilon). The terminal term is O(q^-n). Consequently for q>=cr, uniformly in n>=3r,
    r q^r D <= 4/3+O_c(1/r)+O(epsilon+r q^-2r).
This is separated from the value tending to 2 at n=2r. Below 2r all rough polynomials are irreducible so D=0.

### 2. Uniform near-band estimates

Write n=2r+l, 0<=l<r. Let J=I_n and N be the number of rough polynomials. Their types are irreducible or products of two irreducibles. Divide w by the common irreducible weight (1-q^-n)^-1, denoting the resulting likelihood by W. If degrees d,e are distinct (d+e=n), W-1=(q^-d+q^-e-2q^-n)/((1-q^-d)(1-q^-e)); for equal degrees d the square excess is 1/(q^d-1), and the distinct-pair excess is 2/(q^d-1). There are I_d squares and binom(I_d,2) distinct pairs, whose summed excess is I_d^2/(q^d-1). For unequal degrees the count is I_d I_e. Thus, using the uniform irreducible estimate and summing only positive terms,
    B=sum_(i=0)^l 1/(r+i), S_l=sum_(i=0)^l q^-i,
    N/q^n=(1+B)/n * (1+O(q^-r/2)),
    J/N=(1+B)^-1 * (1+O(q^-r/2)),
    sum_f(W(f)-1)/q^n=q^-r sum_(i=0)^l q^-i/((r+i)(r+l-i)) * (1+O(q^-r/2)).
The count formula uses 1/2 sum 1/((r+i)(r+l-i))=B/n; the equal-degree count correction I_d/2 is exponentially small relative to I_d^2/2. All errors uniform in l and q.

Put delta=E(W-1) under the uniform conditional law. Then D=E[(W-1-delta)_+]/(1+delta)<=delta. As (r+i)(r+l-i)>=r(r+l) and B>=(l+1)/(r+l), we have
    r q^r D <= S_l (2r+l)/(r+2l+1) * (1+O(q^-r/2)).
For l=0,1 all composite weights exceed 1+delta for sufficiently large r uniformly q>=2: their excess is >=q^-r, and delta=O(q^-r/r). Thus D=(J/N)delta/(1+delta) exactly. In particular, with F_l=r q^r D(2r+l,q,r),
    F_0= 2r^2/(r+1)^2 * (1+O(q^-r/2)),
    F_1= (2r+1)/(r+1) * (1+1/q) / (1+(2r+1)/(r(r+1)))^2 * (1+O(q^-r/2)).
The denominator 1+delta is absorbed in the error. These two formulas hold uniformly in q>=2.

### 3. Exclude all other dimensions in the mixed regime

For q>=cr, F_1/2=1+1/q-9/(2r)+O_c(r^-2). For 3<=l<r the uniform bound from step 2, divided by 2, is at most
    (1+1/q+O_c(r^-2)) * (1-(3l+2)/(2(r+2l+1))) * (1+O(q^-r/2))
    <= 1+1/q-11/(2r)+O_c(r^-2),
since the penalty increases in l. This is strictly below F_1/2 for large r. For l=2, put X=q^r(W-1), mu=E X. Step 2 gives r mu/2=1+1/q-4/r+O_c(r^-2) by expanding the positive sum and count. The class with factor degrees r and r+2 has probability 2/r+O(r^-2) (its count is I_r I_(r+2)), and X>=1 there for large r. Since mu=O(1/r), E[min(X,mu)] is at least mu times this class probability. Therefore
    F_2=r E[(X-mu)_+]/(1+delta)<= r mu(1-2/r+O(r^-2)),
so F_2/2<=1+1/q-6/r+O_c(r^-2), also strictly below F_1/2. Combined with step 1 this confines every maximizer to l=0 or 1, uniformly q>=cr for sufficiently large r. The maximum is attained.

### 4. Determine the exact integer crossover

The ratio from step 2 is
    F_1/F_0= (1+1/q) A/B0 * (1+O(q^-r/2)),
    A=(2r+1)(r+1)^3, B0=2(r^2+3r+1)^2.
The unperturbed ratio exceeds 1 iff q<Q(r)=A/(B0-A). Direct algebra gives B0-A=5r^3+13r^2+7r+1 and
    Q(r) = 2r/5+9/25+38/(125r)+O(r^-2).
The fractional parts of 2r/5+9/25 for r modulo 5 are 9/25,19/25,4/25,14/25,24/25. They stay at least 1/25 from integers. Thus for sufficiently large r, floor Q=T and distance(Q,Z)>=1/50. The exact unperturbed difference is (B0-A)/B0 * (Q-q)/q. If q<=2Q its magnitude is bounded below by a positive absolute constant times r^-2; if q>2Q its magnitude is bounded below by a constant times r^-1. The perturbation O(q^-r/2) is exponentially smaller uniformly q>=2 (the unperturbed ratio is bounded). Thus F_1>F_0 iff q<=T, with no ties, for all q>=2 and sufficiently large r. For q>T one has q>=r/3 for large r; step 3 applies with c=1/3 and proves unique global maximality of 2r. For q<=T, step 4 alone rules out 2r regardless of q/r. This proves both statements. QED.

## Exact tests and limitations

Local command python3 research/arith_crossover_check.py executed successfully. Exact Fraction factor-profile comparisons: 666 adjacent-dimension pairs (r=2..80, prime powers <=100 near the threshold plus q=2,3,4,5); five finite exceptions (r,q)=(2,2),(2,3),(3,2),(4,2),(6,3) show why eventual quantifier is essential. 464 near-band profiles in selected r=8,12,16,20,24,32 with zero localization exceptions; 9981 rational cutoff floor checks r=20..10000. These finite checks do not establish the infinite-dimension analytic estimates or a numerical r0. They use exact arithmetic but are not independent review.

Prior art: Gorodetsky–Rodgers (above); Gorodetsky–Kovaleva https://arxiv.org/abs/2307.01344; smooth permutations and polynomials https://doi.org/10.1017/S0305004124000355. Targeted search located related work, not an established priority claim. No proof novelty certification. Local git ls-remote failed DNS and Lean not found; full regeneration, ledger integration, project CI and independent review outstanding. No solved-state promotion. Draft until repository gates. Next: explicit r0, all finite exceptions, smaller-q optimizer localization and external review.
