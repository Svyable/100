# M073 — regular-kernel transfer and improved explicit exponent

2026-11-28; same authorized [claim #416](https://github.com/Svyable/100/issues/416), O-M073-01. Follow-up to [matching-sensitive transfer](M073_COLLISION_TRANSFER.md). Live rank 14. No independent review, no historical novelty claim, no finite adjacency witness, no solved-state promotion.

## 1. Unconditional transfer lemma

Let H be the connected 35-vertex, 66-edge pinned incidence graph. Let U be a symmetric [0,1]-valued kernel on a finite probability space with constant row mean μ>0. Suppose t(H,U) ≤ (1−γ)μ^66 for 0<γ≤1. For every integer n≥2048 γ^−1 μ^−33, a simple graph G on n vertices exists with

    p(G)^66 − t(H,G) > γ μ^66/2.                       (R)

Proof. For any connected simple quotient Q on k≥2 vertices, discard all edges outside a spanning tree (every factor is in [0,1]). Integrate tree leaves successively using the constant row mean. This gives t(Q,U)≤μ^(k−1). The rank-r proper fiber partitions of H (r=35−k) have connected simple quotients, with parallel edges collapsed, so their densities are at most μ^(34−r). Improper partitions have zero contribution. As in the preceding note, each specified partition has weight (n)_(35−r)/n^35≤n^−r. There are precisely 595−66=529 proper rank-one partitions. For rank r≥2 there are at most 595^r partitions: encode each block by a star rooted at its smallest label, and sort the resulting r distinct unordered pairs; the connected components recover the partition. This is an injection, and the crude ordered-list bound suffices. Thus the total noninjective contribution is at most

    529 μ^33/n + μ^34 Σ_(r≥2) (595/(nμ))^r
    = (μ^33/n) [529 + 595²/(nμ−595)].

For the injective contribution use at most t(H,U). Jensen and Bernoulli give E[p(G)^66]≥μ^66(1−66/n). Since μ≤1 and nμ≥2048, the sum of the collision and Jensen penalties is at most

    (μ^33/n)[529+66+595²/(2048−595)]
    = (μ^33/n)·1218560/1453 < 1024 μ^33/n ≤ γ μ^66/2.

The expected deficit is strictly greater than γ μ^66/2, hence some simple G has (R). All maps, not merely injective maps, are counted. No condition on the support size or rationality of U is needed for this finite existence lemma. For irregular U the tree inequality is false: the equal-mass kernel [[1,1],[1,0]] has mean 3/4 but path density 5/8>9/16. The two-clique kernel [[1,0],[0,1]] attains the tree bound even for triangles. Thus regularity is necessary for this proof and the spanning-tree estimate cannot be improved using μ and vertex count alone.

## 2. Source applicability and normalization

Primary manuscript (23 September 2026), equations (3.1), (3.6), (3.12), (3.19), (3.28), (4.1)–(4.2), and Lemma 3.6: [pinned original](https://github.com/openai/math/blob/4eaee87548250b2682affda7d05d947c05554bae/preprints/A-counterexample-to-Sidorenkos-conjecture-September-23-2026/paper.pdf), [readable TeX-derived text](https://wcook04.github.io/plectis-atlas/papers/A-counterexample-to-Sidorenkos-conjecture-September-23-2026.html).

For fixed types and fixed matrix tuple at either endpoint, each activated matrix difference is uniform when the other tuple is averaged. Independent coordinates and normalization of each signed layer imply every activation product has conditional mean one. This also holds for mixtures, thinning and the inactive type. Consequently the rectangular W is biregular with row and column mean one, even for nonuniform type laws. In the crossed symmetrization V((x,y),(x',y'))=W(x,y')W(x',y), the two factors depend on separate variables under the product measure. Every row of V has mean one. Hence every constant scaling U=V/L is regular.

The published quantitative draft [artuskg PR #7, immutable proof](https://github.com/artuskg/sidorenko-template-refinements/blob/06acd4cf46bfe9086f9abc7d85b5c9f171480143/experiments/original-effective-host/recovered/PROOF.md), equations (2.2), (2.4), (2.6), (11.2), (13.2), uses D=7296, r=3648, b(s)=s(s+1)/2. Its scaling in §11 uses only that the signed rank layer is nonempty, hence W≤q^(7b(D)). Instead use the exact signed-layer formula

    p_ξ = [D choose r]_q q^(b(r)−b(D)) P(rank-r square form nonsingular with sign ξ).

Here the form in the last probability is a uniform symmetric r-by-r matrix. Gaussian coefficient ≥q^(r(D−r)) follows factorwise. The leading principal-minor Schur-complement recursion gives P(singular)≤r/q and |P(nonsingular of sign ξ)−1/2|≤r/(2q), since conditional on a nonsingular leading minor the final Schur complement is uniform and otherwise one bounds the exceptional mass by (r−1)/q. For odd prime q≥2r, p_ξ≥q^(−b(r))/4. The rank exponent follows from r(D−r)+b(r)−b(D)=−b(r) at D=2r. Thus K_ξ≤4q^b(r). Each activation uses at most seven coordinates, as (3.12) shows, and thinning only mixes with one. Consequently W≤(4q^b(r))^7, V≤(4q^b(r))^14. Choose exact scale L=2^28 q^(14b(r)); U has μ=2^−28 q^−93180864. This scaling is independent of the negative-correlation argument; the relative deficit γ=1−t(H,V) is unchanged by scaling.

## 3. Composing with the external draft — conditional on its unaudited numerical kernel estimate

The draft's §11–13 reports t(H,V)≤1−2^−Λ with Λ=53303404092753966 for a prime q below 2^F, F=319820424557970218 (above its stated lower threshold, in particular q≥2r). I checked the stated parameter and scaling interfaces, not the full rank-layer estimate in §§2–10 or the draft's proof of the numerical threshold. Therefore the following is a **conditional numerical improvement to that draft**, not an independent unconditional refutation of Sidorenko.

Let γ=2^−Λ and set N'=2^B', where

    B' = 11 + Λ + 33(28+14b(r)F)
       = 983437735063533343076530517.

Then N'>2048 γ^−1 μ^−33, and (R) gives a finite simple host of exactly N' vertices with deficit >γ μ^66/2. A deterministic finite graph search is guaranteed to terminate if those source-kernel estimates hold; the integer acceptance test for strict deficit is hom(H,G) N'^97 < (2|E(G)|)^66. For the stronger specified margin use the exact rational γ μ^66/2 and multiply through by N'^132. The source prime, all graph vertices, and graph search were not instantiated. No practical computation is claimed.

Ablation: with the draft's original scale, regularity alone gives exponent 3933211922426363346413724473, compared with the draft's 7866423844799423288734694969. Combining regularity and tighter scale gives the stated B', approximately 87.4983% smaller in log2(order). The resulting order remains unimaginably large. The comparison is between sufficient bounds, not actual minimum counterexample sizes.

## 4. Verification, boundaries and next falsifier

Local exact standard-library tests checked connectedness of all 529 proper rank-one quotients; signed rank-one layer counts 4 per sign over F_3 and 12 per sign over F_5, and translation invariance at every fixed row; 75 small regular-kernel spanning-tree inequalities; irregular counterexample and sharp triangle; crossed regularity for nonuniform weights; tampered face rejection; exact arithmetic for 1218560/1453<1024 and all three order exponents. See the accompanying checker. These are sequential author-side checks, not an independent referee or formal kernel proof. The finite transfer and scaling derivations do not depend on the external draft's deficit; the explicit numerical exponent does. CI/regeneration not run; branch only, no PR or ledger discharge.

Next decisive tasks: independently inspect the quantitative rank-layer error and pinning/dilution budget in the external draft; derive a certified positive relative deficit with much smaller field dimension, or find a specific counterprofile violating its estimates. Only then attempt a compact deterministic host construction rather than astronomical exhaustive enumeration. Full conjecture resolution and independent review remain separate. No commercially actionable consequence demonstrated.
