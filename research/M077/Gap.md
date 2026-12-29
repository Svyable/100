# An inverse-size gap at four-sparse discrepancy two

For a real matrix with at most four nonzeros per column and column Euclidean norms at most one, take a positive integer d at least the smaller dimension. Then

$$\operatorname{disc}(A)\leq 2-\frac1{16d}.$$

In particular no finite instance attains 2. If the supremum is 2, both dimensions of any sequence approaching it must diverge. This result leaves the uniform constant open.

## Lean reduction

See [Face.lean](Face.lean) and [Gap.lean](Gap.lean). Corner.dichotomy has no graph hypothesis. It proves either the displayed estimate or a square submatrix with exactly four entries in every row and column whose signed half-entry version has a row of absolute load 2 for every signing. Corner.inverse_gap takes the explicit combinatorial hypothesis Corner.Colorable. The final exclusion below uses an external theorem and is outside the Lean proof.

Write B for the proposed bound. If all signings fail, cubical parity gives a nonempty set S of free columns and a fixed assignment outside S. The set of possible oriented violations on the face is symmetric. The rows R that can violate in both directions satisfy |R| ≥ |S|. This is stronger than counting rows of large mass alone.

Each row in R has mass above B on S. The total deficit of columns in S from absolute sum two is less than 1/16, as is the total excess of these rows over B. The column deficit controls the sum of squared deviations of nonzero magnitudes from 1/2. Thus each nonzero on S has magnitude above 1/4. Three entries cannot supply a row of mass above B, by summing

$$x\leq 9/16+4(x-1/2)^2.$$

Counting incidences now forces equality of both sizes and degree four throughout the block. A signing mixing both signs on each of its rows precludes either violation. For example, a positive violation and a possible negative one differ by more than 2B. But at the negative entry of the proposed mixed row the difference contributes at most zero. The remaining absolute mass is at most B. Symmetry already excludes violations elsewhere.

## Exclusion using Thomassen (paper proof)

Choose a perfect matching in the four-regular bipartite support by Hall's theorem. Identify each row with its matched column. For each other entry in row i draw an arc i → j to its column. This simple directed graph has indegree and outdegree three. Each weak component is strongly connected, since every cut has identical incoming and outgoing arc counts.

Encode column sign flips by bits x. Give arc i → j weight one if the original signs in positions (i,i) and (i,j) agree, and zero otherwise. The two signed terms are opposite exactly when xᵢ XOR xⱼ equals the arc weight.

[Thomassen, The even cycle problem for directed graphs, JAMS 5 (1992), 217–229](https://doi.org/10.1090/S0894-0347-1992-1135027-1) gives a directed cycle of even total weight in each component. Its bit equations are consistent. For each remaining vertex choose one outgoing arc decreasing its directed distance to the cycle. Assign bits in order of increasing distance so the chosen equation holds. Every row now has two opposite terms, excluding the second alternative.

## Independent finite checks

Run `python small_blocks.py`. Up to relabelling, orders 4 and 5 have unique supports. At order 6 the complement is a disjoint union of even cycles, indexed by the four partitions of 6 with parts of size at least two. Row and column sign flips normalize any spanning tree to positive entries. The script checks the remaining 35,328 patterns and counts signing pairs modulo global reversal. This check is independent of the graph theorem and is unnecessary for the Lean reduction.
