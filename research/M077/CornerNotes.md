### The construction

Subdivide each face of a cube into n² squares. Take the 6n² squares as columns and the 6n²+2 vertices as rows. Each square has four entries. Each vertex has four incident squares except the eight original corners, which have three.

For each surface edge mark one endpoint. Make the mark count even at every vertex by reversing tree edges from the leaves upward as needed. This works at the root because the total edge count is 12n². At each vertex, assign signs to its cyclic list of incident squares so that the sign changes precisely at the marked edges. Even parity makes each list consistent.

Whatever column signing is applied, the two comparisons across each edge toggle together or stay unchanged. Exactly one endpoint still sees a change. So there are exactly 12n² changes in total. Every nonconstant cyclic row needs at least two. There are at least two constant rows, and either contributes its entire absolute row sum. In Lean, paired comparisons cancel and a zero-weight copy at each corner contributes a positive score. The certificate checks the actual pairings, without assuming the topology.

### Larger computation outside Lean

For n = 1024 I get **1.999997143280** as a lower bound by the same argument with an integer calculation on symmetry classes. This example has 6,291,456 columns. Reflect coordinates to the nearest face boundaries and sort the two remaining distances. These pairs index vertex orbits under cube symmetries. Assign positive integer prices p to the orbits. For each square take weights floor(D pᵢ / √(∑ pⱼ²)) divided by D, with D = 10¹². Integer square roots implement the floor exactly. Each orbit's mean incidence weight on a quarter face is its full mean by symmetry. Multiply by three at the corner and four elsewhere.

Reproduce with NumPy and SciPy from the linked directory. The stopping tolerance only affects the search. The printed lower bound uses integer arithmetic. Numerical solvers may vary in the last digits.

```sh
OPENBLAS_NUM_THREADS=1 python symmetry.py 1024
```

### Why simply increasing n cannot finish this proof

Here is a separate argument on paper. Write L for the minimum absolute row sum on the n-by-n subdivision of each face of a cube, with arbitrary admissible weights on the four vertices of each square. **For every n, L < 2 − 1/2,000,000,000.** This limits the all-aligned-row certificate. It does not give an upper bound on the discrepancy of these matrices.

Set m = 32768. For n < m use the global average 2·6n²/(6n²+2). For larger n choose one corner. In each incident face use the maximum coordinate distance r from that corner. Give a vertex price p = aᵣ² for r < m and zero elsewhere, with aₘ = 0 and dᵣ = aᵣ − aᵣ₊₁ as below. There are 6r vertices at distance r for 0 < r < m. Let P be the sum of prices.

By Cauchy–Schwarz, LP is at most the sum of the Euclidean norms of the four prices on each square. The half-sums of these prices add to 2P − a₀²/2 because the corner has degree three. Each of the three faces has 2r+1 squares in layer r. Each has one or two inner vertices and the rest outer. Its norm exceeds its half-sum by at most dᵣ². Indeed for a = aᵣ, b = aᵣ₊₁, square twice the proposed upper bound and subtract four times the norm squared. For one inner vertex this gives (a−b)²(5a²−14ab+13b²), and for two it gives 8(a−b)⁴.

Thus (2−L)·2P ≥ a₀² − 6∑(2r+1)dᵣ². The following exact integer checks suffice.

```python
m = 32768
d = [10**10 // (2*r+1) for r in range(m)]
a = sum(d)
loss = P = a*a
for r,x in enumerate(d):
    loss -= 6*(2*r+1)*x*x
    a -= x
    P += 6*(r+1)*a*a
assert a == 0
assert loss * 2_000_000_000 > 2*P
assert 4 * 2_000_000_000 > 6*m*m+2
```
