# M073 — connected-label compression of the negative kernel certificate

Same authorized [claim #416](https://github.com/Svyable/100/issues/416), O-M073-01, 2026-11-28. Live rank 14. This is a proof-level improvement to the pinning and reverse-orientation dilution in the effective-host construction, not an independent proof of its geometric rank-layer lemma, an instantiated counterexample, or a novelty/acceptance claim.

## Pinned dependencies

[Effective-host draft](https://github.com/artuskg/sidorenko-template-refinements/blob/06acd4cf46bfe9086f9abc7d85b5c9f171480143/experiments/original-effective-host/recovered/PROOF.md), blob e5f1aaef9c3020054f0221a5b5dedc8260d5d5e4, §§8–10. [Its finite certificate](https://github.com/artuskg/sidorenko-template-refinements/blob/06acd4cf46bfe9086f9abc7d85b5c9f171480143/experiments/original-effective-host/recovered/certificate.json), blob 33b9c7324646508e50be0278751c2e43c1b34b3e. [Original pattern](../data/reference/sidorenko_faces.json). All numerical constants in this note use exact integer arithmetic, not JSON floating-point representations of large exponents. The bound in §7.9 of the draft (uniform rank/parity error C_D q^(-1/6), D=7296, C_D=2^235520 7297^256) remains a dependency, not a result independently proved here.

## 1. Exact compression of the parity expansion

For each part-preserving type map f, let C(f) be the all-nonempty label contribution in §8 of the draft. There are 33 labels alpha_e, one per point pair e, and 66 corner moment factors. At a corner mapped to an incident type pair k, the source support M_k has seven coordinates, with Gamma_k a six-element subset. The moment in (8.3) vanishes unless alpha union beta is contained in M_k. It also vanishes unless alpha symmetric-difference beta is either empty or exactly Gamma_k. In the latter case it vanishes unless the distinguished element of M_k outside Gamma_k belongs to both labels; otherwise the two branches cancel. Nonincident types cannot have a nonzero all-nonempty moment at all.

**Lemma.** For every type map, including repeated values and the reverse orientation, the number of nonzero all-nonempty label tuples is at most 127*2^32 < 2^39. In particular |C(f)|<2^39.

Proof: The graph whose nodes are the 33 point pairs and whose edges are the 66 source corners is connected (reconstructed from the literal faces; each point pair appears in exactly two faces). At any root node, a nonempty label must be a subset of one incident mapped support M_k; thus at most 127 options. Fix a spanning tree. Across each tree edge, given the parent label, the child label is either identical to it or its symmetric difference with that edge's mapped Gamma_k. These are at most two choices, even if some are illegal because of support/emptiness. A root choice and 32 bits uniquely determine a label tuple. All non-tree edges impose additional constraints, never create choices. Each surviving product has absolute value at most one, proving the bound. The same argument works in reversed orientation because mapped corners still use precisely the same moment law (with the type order reversed). No injectivity of f is assumed.

Compared with (8.5) in the draft, replace M_C=2^2178 by 2^39. This uses support and transition constraints, not cancellation of large signed sums. Merely counting support-constrained labels independently would give 127^33, a much weaker bound. Connectedness matters: disconnected label graphs would require a root choice per component.

## 2. Improved rational pinning

A nonzero C(f) requires every source corner to map to an incidence of the type graph H. Thus only graph homomorphisms f:H->H preserving parts can contribute. Root a spanning tree of H at a point vertex. At most 13 choices for its image, at most 6 choices for each of 22 face children, and at most 3 choices for each of 12 remaining point children. Consequently the total number of relevant maps is at most

    13*6^22*3^12 = 909339208851297757298688 < 2^80.

All maps, including repeated types, are still included in the prior normalizers and in the score proof. We do not replace the denominator bound 13^13 22^22 < 2^147 with the homomorphism bound.

Keep the source four-round score (9.2)–(9.8), with B_pin=1548347298342 and identity uniquely maximizing over all part-preserving maps by an integral gap at least one. The exact identity coefficient remains -2^-132. Choose T=2^253 rather than 2^2459. For the normalized rational priors and thinnings (9.5), the total competing coefficient has magnitude < w_id 2^(80+39-253)=w_id 2^-134. As in (9.9), t_0 <= -(3/4)2^-132 w_id. The normalizer bound w_id>2^-(147+253 B_pin) yields

    t_0 <= -m_0,  m_0=2^-Z,
    Z=280+253 B_pin=391731866480806.

The reverse coefficient satisfies |t_1|<2^39 by the first lemma, averaged over its prior.

## 3. Use the full nine-vertex dilution advantage

Choose epsilon=2^-E, E=ceil((Z+42)/9)=43525762942317. The source uses 13 active types in the forward orientation and 22 in the reverse. Therefore epsilon^9 2^39 <= m_0/8 by 9E>=Z+42. This uses the ninth power rather than replacing epsilon^9 with epsilon as in (10.1). Let alpha=m_0 epsilon^13=2^-A. Then

    A=Z+13E=957566784730927,
    a_infty <= 1-alpha, b_infty <= 1+alpha/8.

Both are nonnegative parity averages, so their product is <=1-7alpha/8. With the draft's uniform coordinate error hypothesis, retain its H_c=66*2^2210 and J_q=64 H_c C_D/alpha. For odd prime q>16D+J_q^6, each orientation's field error is <=alpha/64. The product error is <=4 alpha/64; hence t(H,V) <= 1-alpha/2. Set

    Lambda=A+1=957566784730928.

Using 66<2^7 and 7297<2^13 yields J_q<2^(A+241071); the same prime-search lemma in §13 therefore gives a prime q<2^F_q above the threshold, where

    F_q=2+6(A+241071)=5745400709831990.

These are about 1.79645% of the draft's respective original exponents Lambda=53303404092753966 and F_q=319820424557970218 (98.20355% reduction in logarithmic sufficient bounds, not actual graph sizes).

Combining with [regularity and normalization](M073_REGULAR_TRANSFER.md), conditional on the uniform rank/parity error estimate and those previously stated kernel interfaces, a sufficient simple host order is 2^B_new with

    B_new=11+Lambda+33(28+93180864 F_q)
         =17666926272513384845030743.

The new pinning parameters retain source-realizable rational vertex priors, whole-law thinning, and exact clone weights with the substitutions for T and epsilon. The direct [polynomial adjacency rule](M073_POLYNOMIAL_HOST.md) can also use the resulting kernel; no numerical bound for its host order is asserted here. The host is not constructed or evaluated at this scale.

## 4. Exact checks, falsifiers and scope

The author-side JavaScript reconstruction on the pinned certificate and a separately executed Python reconstruction of the same finite calculations independently constructs the corner-to-pair graph, confirms 33 nodes, 66 edges, connectedness, seven-element support at every corner and the identity support intersections. For each of both signs, directly sums both signed-activity distributions over every alpha,beta in the seven-coordinate space, checking all 32768 exact moments against (8.3), empty/nonempty cancellation and the two-choice transition rule. Rebuilds all four refinement rounds, scores and shifts from the faces (not from certificate score arrays): class counts (3,1),(3,7),(13,7),(13,22); E_id=115295183886, max_a=127937502468, max_b=20679552 and B_pin=1548347298342. The output also checks the homomorphism tree bound, reverse dilution inequality, and exact new exponents with BigInt. The retained standard-library checker is [m073_connected_label_pinning.py](../scripts/m073_connected_label_pinning.py). Both executed reconstructions returned 32768 moments, all four class counts, B_pin and every new exponent exactly as stated. The Python calculation was executed as a local equivalent of the committed checker, not a checkout of its exact blob. A separate local NumPy modular-elimination replay also verified all 595 single color collisions retain rank 66 for the previous polynomial construction, and independently computed its 54-vertex toy graph density as 40/81. This is finite author-side corroboration of the analytic derivation, not independent review. The input can be tampered with to falsify source fidelity; the disconnected support graph would falsify the one-root argument. No global field or enormous host was allocated. Full repository regeneration and CI were not run.

Next decisive falsifier is the actual uniform geometric estimate in draft §7.9: a rank/activity/sign profile violating C_D q^(-1/6), or an unproved inequality among its dependent orbit and residual bounds. Review those dependencies rather than further optimizing already astronomical parameters. No Solved promotion, obligation discharge, historical novelty classification or commercial handoff.
