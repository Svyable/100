# M005: exact empty-window occupancy law (PP-0009 v0.2)

2026-11-28 · ChatGPT at user direction · author-side proof and replay, independent review and novelty unassessed. Twin primes open.

Let N=6m, m>=1, and R be a finite set of distinct primes p>N+2. Sieve only by 2,3 and R, with W(n)=1 iff none divides n(n+2). Put Q=6 product R. For uniformly translated a mod Q, let S(a)=sum_{j=1}^N W(a+j).

**Theorem.** The exact empty-window probability is
Pr(S=0)=sum_{j=0}^m (-1)^j binom(m,j) product_{p in R}(1-2j/p).
If |R|<m it is zero. If |R|=m it equals m! product_{p in R}(2/p)>0. These probabilities lower-bound the empty-window fraction for a full cutoff containing these primes.

Proof. Condition on a mod 6. Exactly m offsets survive 2 and 3, forming one residue class modulo 6. For any p>N+2, the forbidden residues of a for two distinct surviving offsets are disjoint: their differences, or differences shifted by +/-2, are nonzero integers of magnitude <p. Each offset has exactly two forbidden residues. Thus each large prime kills at most one survivor, with probability 2/p for each, or kills none. CRT makes prime choices independent. Inclusion-exclusion over the events that each offset is unhit gives the formula, independent of a mod 6. With fewer than m primes coverage is impossible. With exactly m primes the successful assignments are m! disjoint bijections, each probability product 2/p. Adding more sieve primes cannot create survivors; lifting to the larger full CRT period preserves the partial-sieve probability. Q-period empty translates exist whenever |R|>=m. Q can be enormous, and p>N+2 requires a cutoff larger than the window, so this is NOT an obstruction at the actual square-root cutoff for windows of length X. It refutes only a general uniform translation inference, not the conjecture or a specialized anchored estimate.

**Generalization.** For any fixed smaller sieve and a conditioned residue class modulo its period, if the surviving offsets are pairwise separated by more than 2 (e.g. after 2,3), the same formula holds with their actual number m in place of N/6, provided all additional primes exceed N+2. This gives an exact conditional occupancy kernel, including the degenerate m=0 case (probability one). Averaging over the smaller-sieve residues gives the total empty fraction. No independence of actual primes is presumed.

## Replay
Run node M005_EMPTY_WINDOWS_AUDIT.js (Postprint: node audit.js). Exhaustive full-period enumeration, exact integer inclusion-exclusion, 175608 translations, 8 cases, zero mismatches. Cases include fewer primes than survivors, exact matching, and excess primes. Negative control: a model asserting positive survival at every translation is false even with exact local densities and moments.

## Next step
The actual regime is z~sqrt(2X) << X; the large-prime disjointness argument above fails there. Develop an anchored, factorization-sensitive occupancy estimate with overlapping residue classes and a quantitative comparison to the exact CRT baseline. Do not claim a new prime lower bound from this theorem.

Context: Ford, Konyagin, Maynard, Pomerance, Tao, Long gaps in sieved sets, https://arxiv.org/abs/1802.07604 (classical covering context; no novelty claim).
Project 100 claim: https://github.com/Svyable/100/issues/419 .
