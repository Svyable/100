# M073 — matching-sensitive finite-host transfer (candidate)

**Claim:** [#416](https://github.com/Svyable/100/issues/416), O-M073-01, scope SHA-256 4f163ace79697a263a69092f249044339d4f0bf5ea87b68840be0fd30b8dcbd9. Date 2026-11-28.

**Classification:** an author-derived quantitative refinement of the finite-host transfer step, not a newly discovered counterexample to Sidorenko, independent review, or discharge of O-M073-01. No explicit violating host or numerical deficit for the source counterkernel has been obtained.

## Precise statement

Let H be the source-pinned incidence graph of 22 triples on 13 points in [sidorenko_faces.json](../data/reference/sidorenko_faces.json). Let U be any symmetric [0,1]-valued kernel on a finite probability space, with mean μ>0, τ=t(H,U), and strict deficit Δ=μ^66−τ>0. Put A(μ)=78μ^12+451μ^13. For each integer n≥35, a sufficient condition for a simple n-vertex host G satisfying t(H,G)<p(G)^66 is

    Δ > (A(μ)+66μ^66)/n + 163625 μ/n².                 (1)

A second sufficient condition, often tighter at small μ, is

    Δ > (A(μ)+66μ^66)/n
        + Σ_(r=2)^33 S(35,35−r) μ^max(1,13−r)/n^r,     (2)

where S denotes Stirling numbers of the second kind. These inequalities concern the existence and size of a host, not an unconditional lower bound on Δ for the manuscript's counterkernel. They can be used together with the original sufficient condition n>(595+66μ^66)/Δ (Lemma 3.6).

## Derivation

Sample n independent labels from the probability space of U. Given the labels, sample an independent Bernoulli edge for each distinct unordered vertex pair with probability U at the corresponding labels. The resulting G is simple and E[p(G)]=(1−1/n)μ with p(G)=2|E(G)|/n².

Partition the 35 vertices of H by the fibers of a uniformly random map f to [n]. For a specified partition π with k blocks, its probability is (n)_k/n^35, where (n)_k=n(n−1)...(n−k+1). A block containing an edge contributes zero (no loops). Otherwise let H/π be the simple quotient: retain a single copy of every edge even if several source edges map to it. Conditional on π, the expected homomorphism indicator is t(H/π,U). This follows from independence of labels at distinct image vertices and of Bernoulli trials at distinct unordered host pairs. It does not count repeated host edges as independent trials. Therefore the exact identity is

    E[t(H,G)] = Σ_(π proper) (n)_|π|/n^35 · t(H/π,U).

For any graph Q with a matching of size d, t(Q,U)≤μ^d, since every factor lies in [0,1], and the factors along a matching use disjoint labels and have expectation μ. The pinned H has a 13-edge matching, e.g. (0,16),(1,20),(2,22),(3,24),(4,26),(5,30),(6,33),(7,27),(8,32),(9,34),(10,29),(11,28),(12,31), using point IDs 0..12 and face IDs 13..34.

**Rank-one collisions:** a rank-one partition identifies exactly two vertices. The 66 adjacent pairs contribute zero. Of the 529 nonadjacent pairs, 78 point–point pairs yield quotient matching number 12, 231 face–face and 220 point–face pairs yield matching number 13. The certificate constructs a matching saturating the cover given by the images of the 13 original point vertices, using augmenting paths to the complement; the same cover proves maximality even for the nonbipartite cross quotients. A separate NetworkX general-graph matching computation returned the same counts. Thus the sum of rank-one quotient densities is at most A(μ). Its contribution is at most A(μ)/n.

**Higher collisions:** rank r=35−|π| identifications destroy at most r edges of the original matching: when merging two vertices, discard at most one matching edge to avoid a shared endpoint (if the two are endpoints of one matching edge, discard that edge). A proper quotient retains at least one edge. Thus its matching number is at least max(1,13−r). There are at most S(35,35−r) partitions of rank r. This proves the tail in (2). Alternatively the probability of rank≥2 is bounded by 163625/n²: any such partition contains either a triple identified to one image or two disjoint pairs identified within their respective pairs. There are C(35,3)+3 C(35,4)=163625 such constraints, each with probability n^−2. Each proper quotient has density at most μ, proving the tail in (1). The injective contribution is at most τ. Jensen and Bernoulli give E[p(G)^66]≥μ^66(1−1/n)^66≥μ^66(1−66/n). Subtracting the upper bound on E[t(H,G)] proves that (1) or (2) implies strict positive expectation of p(G)^66−t(H,G), hence a realization with strict positive deficit. No conjectural inequality is used in this transfer lemma.

For a tighter implementation, keep falling-factorial probabilities instead of n^−r and use the exact Jensen expression. Given rational μ and Δ certified for the actual counterkernel, the criterion is decidable by rational arithmetic and eventually succeeds. Deterministic exhaustive search over all simple n-vertex graphs then terminates with a witness (not a practical algorithm). In the pinned incidence pattern, the integer certificate is S n^97<(2e)^66 where e is the number of host edges and S is the sum over all assignments of the 13 point vertices of the product of the 22 corresponding common-neighbor counts. This equals hom(H,G), since face images can be independently chosen and repetitions are allowed. No host was enumerated or represented as found here.

## Reproduction and adversarial controls

Run the standard-library script in this branch:
    
    python3 scripts/m073_collision_transfer.py data/reference/sidorenko_faces.json

The source-pinned quotient checker verifies all 529 distinct nonedge contractions, not a random sample. It verifies actual matching edges and distinct endpoints; the point cover establishes the upper bound. A separate general-graph matching run (NetworkX) returned 78 point contractions of matching number 12, 231 face and 220 cross contractions of matching number 13. An exact small control enumerates all label assignments and host edge sets for a three-vertex path and a two-label kernel. It verifies the partition identity and rejects counting a repeated host edge twice, which gives a different rational result. A corrupted input face table is rejected. The Stirling coefficient S(35,33)=163625 is checked against the closed form.

Local standard-library replay output: 529 quotient matchings passed; exact path control 541/2592; tamper controls rejected. Elapsed 1.35 s, reported peak RSS 96272 KiB in the local container; not a performance guarantee. The original local script SHA-256 was af5db9f240793dde91d308d0d5b8773b84701f6077912ff6f0dd87e0eb12d1d8. No independent person reviewed the derivation; the separate matching implementations are author-side corroboration. Full repository regeneration and CI have not been run.

Illustration only: at hypothetical μ=1/2, A=607/8192≈0.07410 instead of the source's collision coefficient 595. At n=10^12 the full bound (2), multiplied by n, is about 0.07409668. The actual source kernel's μ and Δ have not been evaluated. This is an asymptotic coefficient improvement, not an instantiated host-size saving or customer benefit.

## Source and resolution boundary

- [Original manuscript, September 23 2026, pinned release](https://github.com/openai/math/blob/4eaee87548250b2682affda7d05d947c05554bae/preprints/A-counterexample-to-Sidorenkos-conjecture-September-23-2026/paper.pdf); [readable TeX-derived mirror, Lemma 3.6](https://wcook04.github.io/plectis-atlas/papers/A-counterexample-to-Sidorenkos-conjecture-September-23-2026.html). The source uses the collision bound 595/n. This refinement replaces that term by a matching-sensitive estimate. It does not modify the difficult rank-layer kernel construction. A targeted literature check found [an effective-host draft](https://github.com/rohanarun/sidorenko-template-refinements/pull/7), which claims an explicit enormous size bound for the original H; its exact proof has not been independently checked here and no comparison of concrete host sizes is claimed. Historical novelty of this refinement remains unresolved.
- [Pinned formal challenge](https://github.com/openai/math/blob/4eaee87548250b2682affda7d05d947c05554bae/lean/ComparatorChallenges/SidorenkoCounterexample.lean): directly inspected. Its H is the pinned incidence graph, homCount counts all adjacency-preserving maps, edgeDensity is 2e/n², and main asserts a nonempty finite simple host with at least one edge and strict inequality. The challenge's sorry is the specification placeholder, not the separate solution proof. The [external assessment and replay index](https://wcook04.github.io/plectis-atlas/statements/SidorenkoCounterexample.html) reports three successful external Comparator replays; cert-machine reports both Lean and nanoda acceptance. [Haivian's Oct 17 audit](https://haivian.com/validation-journal/finite-host-sidorenko-counterexample-audit-formal-verification/) reports review of the full conventional proof and successful Lean replay, while explicitly disclaiming external human peer review. These are materially stronger evidence of the unconditional existential refutation than the old host-extractability gap alone. They are not a locally reproduced full proof, a substitute for the repository's required maintainer investigation of two distinct same-scope external reviews, or an explicit adjacency witness.
- Existing [witness extractability note](M071_M073_WITNESSES.md) and [claim review](CLAIM_REVIEWS_2026.md) remain authoritative about the missing explicit host. The source theorem, if accepted, negates M073 in full; it is an external discovery. The forcing consequence is outside the formal statement. An existential proof is logically sufficient to refute the conjecture; an adjacency list is a separate stronger witness-replay goal.

**Next falsifier:** independently reproduce all cover-saturating matchings and the collision identity; compare the effective-host draft's quantitative analytic estimates to the exact source kernel, extract a rational μ and positive Δ, and try to instantiate a compressed finite host or certify its exact integer inequality. Separately investigate the independence, source versions and scope of the external reviews under docs/RESEARCH_ENGINE.md. No Solved-state, novelty acceptance, or commercial handoff. Keep O-M073-01 open.
