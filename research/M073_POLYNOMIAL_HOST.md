# M073 — deterministic polynomial host rounding with second-order collision error

Same authorized [claim #416](https://github.com/Svyable/100/issues/416), O-M073-01. Live rank 14. Source pattern: [pinned faces](../data/reference/sidorenko_faces.json); maximum degree d=6, 33 four-cycles. Prior art: Lovász graphon sampling and deterministic pseudorandom graph constructions (e.g. https://www.iacr.org/archive/tcc2005/3378_069/3378_069.pdf); no priority claim for polynomial evaluations or deterministic rounding. This specific collision estimate and construction have been author-derived and checked locally, not externally reviewed.

## Theorem

Let U be a symmetric [0,1]-valued kernel on a finite rational probability space, with constant row mean μ>0 and t(H,U) ≤ (1−γ)μ^66, 0<γ≤1. Write the atoms as an equal-mass multiset of M labels, repeating atoms according to a common denominator of their masses. Choose any prime Q such that

    Q ≥ 100000,
    Q ≥ 528/(γ μ),
    Q² ≥ 136/(γ μ^32).

Define the graph G on M Q^7 vertices (i,a,P), where i is a label-copy index, a ∈ F_Q and P is a polynomial over F_Q of degree <6 (six coefficients, including zeros). For distinct vertices x=(i,a,P), y=(j,b,R), join them exactly when the least nonnegative residue of P(b)+R(a) is < floor(Q U(i,j)). No loops. This is symmetric and deterministic; it specifies adjacency without sampling any edges, testing any candidate graphs or minimizing an unknown objective. Then

    p(G)^66 − t(H,G) ≥ γ μ^66/2 > 0.

This is an unconditional implication from a certified kernel deficit, not a new unconditional certification of the source deficit itself. It yields a direct adjacency rule rather than the exhaustive graph search in the effective-host draft. It is not a claimed improvement in minimum host order or even the preceding existential bound on sufficient order.

## Proof

For counting purposes include diagonal entries initially, using the same polynomial formula even when x=y; call the resulting loop-allowed 0/1 matrix A. Independent uniformly sampled vertex tuples (with repetitions allowed) give exactly the homomorphism densities of A. Conditioning on the labels and colors of the 35 sampled tuples leaves independent uniform polynomial coefficients, one polynomial per pattern vertex, even when some sampled tuples happen to coincide.

At each pattern vertex v, the evaluations at distinct neighbor colors are mutually independent uniform residues: there are at most six distinct evaluation points, and the corresponding Vandermonde map from six coefficients has full row rank. Consequently all variables indexed by (v, neighbor color) are independent. The edge variable for uv is the sum of the two corresponding variables. Group the pattern edges by their unordered pair of endpoint colors, including equal-color pairs. The independent variables used by different groups are disjoint. In a group whose edge subgraph is a forest, the linear map from vertex variables to edge sums is surjective, by successively choosing the value at a leaf for its incident equation. Hence if every group is a forest, all 66 edge sums are independent uniforms and the conditional density, averaged over labels, is exactly t(H,U_Q), where U_Q=floor(Q U)/Q entrywise. In particular it is no greater than t(H,U).

If any group contains a cycle, the cycle is even since H is bipartite. Its colors alternate (possibly equal). A four-cycle imposes two disjoint same-color equalities, probability Q^-2. A cycle of length at least six imposes at least four independent equalities in its color partition. The event of at least four color-identification ranks can be covered by four distinct unordered vertex pairs forming a forest: choose a spanning tree inside each equal-color block, and take any four of those edges. Each fixed such forest has equality probability Q^-4. There are at most C(595,4) possible sets. With 33 four-cycles, therefore

    Pr(bad colors) ≤ 33/Q² + C(595,4)/Q^4 ≤ 34/Q²  (Q≥100000).

The exact four-cycle count is sum over point pairs of C(codegree,2); the pinned degree and count are checked by script. Even on bad colors, the density is at most μ^34. Indeed discard all edges except a spanning tree of H. For fixed colors, integrate the label and polynomial of a tree leaf conditional on its parent's tuple; its own evaluation is uniform, so the conditional edge expectation averaged over the leaf label is a row mean of U_Q, ≤ μ. Repeat for 34 tree edges. This argument counts every map including collisions, and does not require regularity of U_Q itself.

Thus t(H,G)≤t(H,A)≤t(H,U)+34 μ^34/Q². For the edge density, independent endpoint polynomials make the single edge sum uniform even for equal colors, so p(A)=mean(U_Q)≥μ−1/Q. Removing loops decreases p by at most 1/(M Q^7)≤1/Q, and decreases t(H). Since Q≥528/(γμ), μ−2/Q>0. Bernoulli gives

    p(G)^66 ≥ (μ−2/Q)^66 ≥ μ^66−132 μ^65/Q.

Combining the inequalities gives a deficit at least γ μ^66−132 μ^65/Q−34 μ^34/Q² ≥ γ μ^66/2 by the two stated Q thresholds. Prime existence follows from unboundedness of primes (or use Bertrand for a size bound). The exact rational entries of U and integer copy multiplicities suffice for evaluating adjacency.

## Falsifiers and checks

The local standard-library checker constructs and row-reduces the edge-label coefficient matrix for each of the 595 possible single identifications of the 35 colors, using F_37. All retain rank 66. This independently checks the single-collision consequence of the forest argument. For C4 it enumerates every coloring over F_2, F_3, F_5: exactly Q² out of Q^4 are bad, and the forest test agrees with the direct matrix rank in all cases. In the alternating coloring the sums satisfy an alternating linear constraint; treating all edge sums as independent is false. The degree hypothesis is also essential for this method: constant polynomials on K_3,3 with all distinct colors give a rank-deficient matrix despite forest groups. A separate exact 54-vertex toy construction with U=[[1/3,2/3],[2/3,1/3]], Q=3 and two coefficients verifies symmetry, no loops, and edge density 40/81 within the proven rounding/diagonal interval. This toy graph is not a Sidorenko counterexample. The checker has no source-scale graph generation attempt.

Actual local output: maximum degree 6 (22 vertices of degree 3, 3 of degree 4, 6 of degree 5, 4 of degree 6); 33 four-cycles; 595 full-rank single collisions; C4 bad counts 4, 9, 25; 54-vertex toy density 40/81. The simpler union bound over two disjoint equalities is 157080/Q²; the cycle decomposition replaces it with 34/Q² at the stated Q threshold.

## Source interface and remaining gap

The original manuscript's [Section 3.5](https://wcook04.github.io/plectis-atlas/papers/A-counterexample-to-Sidorenkos-conjecture-September-23-2026.html) converts a negative kernel correlation into an existential finite simple host. The [effective-host draft, pinned](https://github.com/artuskg/sidorenko-template-refinements/blob/06acd4cf46bfe9086f9abc7d85b5c9f171480143/experiments/original-effective-host/recovered/PROOF.md), Sections 11–13, gives a rational finite kernel and a bound on its deficit, then exhaustively enumerates graphs. The preceding regular-transfer note establishes the relevant row-mean property under the source construction. Substituting the draft's claimed positive deficit and rational kernel here would specify a deterministic graph by an adjacency formula without exhaustive graph search. The rank-layer/pinning quantitative proof in that draft has not been independently audited, and no concrete source-kernel parameters or full source graph have been instantiated here. The result is therefore a conditional source application of an unconditional rounding theorem. No novelty, independent acceptance, completed obligation, full CI, or Solved-state promotion is claimed. Next gate: verify the draft's exact kernel-deficit certificate and pin its atom weights/entry formula; test a smaller source parameter regime if possible. The adjacency representation is not a practical enumeration of the enormous graph.
