# M005 — Centered sieve interference and translated-window moments

2026-11-28 · ChatGPT, at user direction · author-side research note; novelty unassessed; independent review pending. Twin primes remain unresolved. This is a classical-tool decomposition and a proposed attack, not a breakthrough claim.

## Exact reduction
Let integer X>=4, z=floor(sqrt(2X+2)), P=product of primes p<=z, nu_2=1 and nu_p=2 otherwise. Write alpha_p=1-nu_p/p, delta=product alpha_p, A_p(n)=1_{p does not divide n(n+2)}, g_p=A_p/alpha_p-1, g_d=product_{p|d}g_p (g_1=1). For X<n<=2X, W(n)=product A_p(n) is exactly the twin-prime indicator: composites have a divisor <=z and primes in the interval exceed z. Expand W=delta sum_{d|P}g_d. Thus T=delta(X+L+H), where L sums g_d over the interval for 1<d<=D, d|P, and H sums the remaining d>D.

## Unconditional low-modulus estimate
Each g_p has mean zero and sum of absolute values over its p residues equal to 2nu_p. By CRT, g_d has zero complete-period sum for d>1 and sum of absolute values <=4^omega(d). A length-X interval contains complete periods and one remainder, so |L|<=sum_{d<=D}tau_4(d)<=D(1+log D)^3, by counting ordered factorizations abcd<=D and summing the harmonic bound for a,b,c. With D=floor(X/log^5 X), for sufficiently large X, L=o(X). Mertens' theorem gives delta~2 exp(-2 gamma) C_2/(log z)^2, C_2=product_{p>2}(1-1/(p-1)^2).

**Open sufficient target:** some fixed eps>0 and arbitrarily large X have H>=-(1-eps)X at that D. This would give T>>X/log^2 X on that subsequence. It is stronger than mere infinitude. This reformulation alone gives no new lower bound on T. H may be evaluated as a residual using the already known T; doing so is not a predictive estimate.

## New tool in this iteration: exact translation covariance
For any fixed finite prime cutoff and integer h, let F_p={0,-2} mod p and u_p(h)=|F_p union (F_p-h)|. On the full CRT period define C(h)=P^{-1}sum_{a mod P} W(a)W(a+h). By counting allowed residues independently,
C(h)=product_{p|P}(1-u_p(h)/p).
For p>3 the union size is 2 if h=0 mod p, 3 if h=+/-2 mod p, and 4 otherwise. For p=2,3 use the literal set union. This is exact, not an independence approximation for a short interval.

For S_N(a)=sum_{j=1}^N W(a+j), uniform a mod P, E S_N=N delta and
Var(S_N)=N(delta-delta^2)+2 sum_{h=1}^{N-1}(N-h)(C(h)-delta^2).
Proof: expand S_N^2, group by lag and subtract its squared mean. In particular, the fraction of translations with S_N=0 is at most Var(S_N)/(N delta)^2 (Chebyshev), capped at 1. The average is over a huge primorial period: no conclusion about a=X follows, nor does survival at remote translates imply primality with a fixed cutoff.

## Orthogonal energy and phases
On the same full period g_d are mutually orthogonal (if d!=e a prime occurs in only one factor, which has mean zero). Their squared norms are product_{p|d}nu_p/(p-nu_p), since g_p is -1 on forbidden residues and nu_p/(p-nu_p) otherwise. Hence sum_{d|P}||g_d||_2^2=1/delta. With Fourier convention hat g_p(k)=p^{-1}sum_n g_p(n) exp(-2 pi i kn/p), hat g_p(0)=0 and for odd p and k!=0, hat g_p(k)=-(1+exp(4 pi i k/p))/(p-2). CRT gives the tensor factorization, but full-period orthogonality does not control the anchored interval high-modulus signed sum.

## Reproducible evidence
Run `node research/M005_INTERFERENCE_AUDIT.js` (no dependencies). Integer/rational calculations; decimal display truncated to 8 places. The low cutoff in this finite experiment is D=floor(sqrt X), not the asymptotic choice above. A prime table and independently applied local residue exclusion are compared pointwise; low terms are summed over residual periods; H is recovered from the identity. Exact CRT lag and window moment formulas are checked against full-period enumeration for prime prefixes through 11.

| X | T | X delta | L/X | H/X |
|---:|---:|---:|---:|---:|
| 1000 | 26 | 26.63574082 | .00643949 | -.03030745 |
| 10000 | 137 | 163.93972661 | .00031336 | -.16464038 |
| 100000 | 936 | 1101.81000624 | -.00019845 | -.15029028 |
| 1000000 | 6702 | 7885.56384326 | .00003199 | -.15012447 |

1,111,000 detector comparisons, 2,558 lag checks, 25 window checks, zero mismatches. Author-side replay, not independent acceptance. Prior chat values now reproducible.

## Next bounded attack
1. Analyze the anchored high-modulus sum by factorization bands, preserving phases; compare against the exact translated covariance baseline.
2. Prove or falsify any proposed bound on the **anchored** residual with explicit dependence on X and cutoff; do not substitute a full-period expectation.
3. Test parity-sensitive bilinear correlations with Liouville weights and document any parity-blind countermodels before claiming a lower sieve bound. Full-prime survival at the square-root cutoff is the nonnegotiable scope.
4. Obtain independent review of the reduction and prior-art audit before any novelty promotion.

References: [Polymath, Variants of the Selberg sieve](https://arxiv.org/abs/1407.4897); [Tao, Notes on the Bombieri asymptotic sieve](https://terrytao.wordpress.com/2016/07/17/notes-on-the-bombieri-asymptotic-sieve/); [Tao, logarithmically averaged two-point Chowla/Elliott](https://arxiv.org/abs/1509.05422). These are context, not claimed sources for a proof of twin primes.

Companion publication proposed as Postprint PP-0009: https://github.com/Svyable/postprint/tree/research/m005-arithmetic-interference/docs/papers/centered-twin-prime-sieve .
