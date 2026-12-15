# Arithmetic positivity transfer: first scoped audit

Work item: X-ARITH-POSITIVITY-TRANSFER; claim #421.
Status: author-checked candidate consequences of known mathematics, not independently accepted; novelty not assessed. No change to active problems or solved status.

## Source and prior art

The initiating screenshot (page 176, Lemma 14.33 and Proposition 14.34, exact manuscript edition not pinned) gives nonnegative normalized weights for a self-adjoint idempotent in a finite group algebra and identifies the Gelfand–Graev weights for squarefree GL labels. The likely source repository is https://github.com/jimjamzola/RH-Alpoge-Reconstruction; no RH inference is made here.

* Hansen and Schmutz (1993), https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/how-random-is-the-characteristic-polynomial-of-a-random-matrix/7D3D4A733D5C757ED4113DEC48A8496E
* Fulman, cycle indices (1997), https://arxiv.org/abs/math/9712239
* Gorodetsky and Rodgers, Traces of powers of matrices over finite fields (2019), https://arxiv.org/abs/1909.03666 — Theorem 3.4 and Lemma 3.7 already give the characteristic polynomial mass and divisor convolution. The geometric sampler below is a reformulation, not a claimed new theorem.
* Gorodetsky, smooth polynomials (2022), https://arxiv.org/abs/2203.04657 — related factorization statistics; comparison of exact conditional bounds remains open.

## Definitions and known input

For prime power q and n>=1, let P_n be the characteristic polynomial law of uniform GL(n,q), and Q_n the uniform law on monic degree-n polynomials with nonzero constant term. P_0=Q_0 is a point mass on 1. For f=product_i f_i^m_i, d_i=deg f_i, classical rational canonical form counting yields

    P_n(f) = q^(-n) product_i product_{j=1}^{m_i} (1-q^(-d_i*j))^(-1).

Equivalently, the semisimple centralizer is product_i GL(m_i,q^d_i). Its unipotent count is |C|_p^2 (classical), giving probability |C|_p/|C|_{p'}. For GL the Gelfand–Graev regular character degree formula gives the same quotient after normalization, using Jordan decomposition and multiplicity one; this representation-theoretic bridge is a classical-input argument, not Lean-checked.

## Exact geometric sampler (known convolution reformulated)

Lemma 3.7 of Gorodetsky–Rodgers is P_n(f)=q^(-n) sum_{h|f} P_deg(h)(h). Group by degree k=deg h and count monic nonzero-constant polynomials of degree n-k: (q-1)q^(n-k-1) when k<n, 1 when k=n. Thus sample K with Pr(K=k)=(1-1/q)q^(-k) for k<n and q^(-n) at k=n. Given K, independently sample F~Q_(n-K), H~P_K. The product FH has law P_n, and Pr(K>=r)=q^(-r) for 0<=r<=n. In particular TV(P_n,Q_n)<=1/q.

## Conditional transfer candidate

For 2<=r<=n define E_r as polynomials all of whose irreducible factors have degree >=r. Assume P_n(E_r)>0 (the laws have the same support).
If 0<K<r then FH cannot be in E_r. The K=0 branch conditioned on E_r is precisely Q_n(.|E_r). The remainder is a positive measure with total unconditioned mass at most q^(-r). Therefore

    TV(P_n(.|E_r),Q_n(.|E_r))
      <= 1 - (1-1/q)Q_n(E_r)/P_n(E_r)
      <= q^(-r)/P_n(E_r).

For r<=n<2r, E_r consists only of irreducibles, for which the mass formula is constant, so the conditional TV is exactly zero. For n>=2r the discrepancy need not vanish: q=2,n=4,r=2 gives P_n(E_r)=13/45 and conditional TV=3/52. This is a candidate transfer estimate, not an originality claim. The denominator matters; no unconditional q^(-r) conditional-TV claim is made.

## Author-side evidence

Run python3 research/arith_positivity_check.py. Exact rational arithmetic; matrix enumeration via determinant/principal minors and separate polynomial factorization/divisor convolution. Negative controls reject the uniform law for n>=2 and extrapolation of the squarefree formula to repeated factors. Local author run:

    q=2 n=1 GL=1 TV=0
    q=2 n=2 GL=6 TV=1/6
    q=2 n=3 GL=168 TV=3/14
    q=2 n=4 GL=20160 TV=19/90
    q=3 n=2 GL=48 TV=1/8
    q=3 n=3 GL=11232 TV=16/117
    q=5 n=2 GL=480 TV=1/12

Finite checks are reproductions, not proof of all n or all prime powers. The checker handles prime fields only. No independent acceptance.

## Next gate

Originality audit of conditional rough-factor bounds; formalize finite probability mixture lemma first, then the polynomial divisor identity if existing Lean dependencies suffice. Other classical groups require separate analysis and cannot be inferred from GL. DeepMind Formal Conjectures is a statement catalogue, not the default destination for already-proved auxiliary lemmas; Mathlib is the eventual reusable-lemma target subject to its contributor policy. No external submission yet.

Local repository checkout and Lean are unavailable in this execution environment; full regeneration, outcomes ledger integration, project CI, and independent review are outstanding. Draft only: do not merge before required repository gates pass.
