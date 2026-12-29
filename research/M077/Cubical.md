# A sharp column-sum bound for real discrepancy

**Research note · Svyable/100 · follow-up to #444.** Author-side formalization for independent review. No priority claim.

## Statement

For every finite real matrix $A$ and $B\ge0$ with $\sum_i |A_{ij}|\le B$ for every column $j$, there is one signing of the columns such that

$$
\left|\sum_j A_{ij}\varepsilon_j\right|\le B\qquad\text{for every row }i.
$$

The factor one is sharp already for a one-entry matrix. There is no support restriction. In particular, for columns of Euclidean norm at most one with at most three nonzeros, the exact worst-case discrepancy is $\sqrt3$. This concerns a single final sum. It imposes no prefix, online, or sign-repair requirement.

## A face lemma

Use the cube with vertices $\{-1,1\}^n$, $n\ge1$. Label vertices by nonempty sets of signed indices $+i,-i$. No vertex has both signs of the same index. Opposite vertices have opposite label sets. For a face $F$ write $L(F)$ for the union of its vertex labels.

**Claim.** Some positive-dimensional face $F$ has $L(F)=-L(F)$ and at least $\dim F$ distinct opposite pairs.

Here is a proof using only finite sums modulo two. A chain is a formal sum of faces or simplices with coefficients in $\mathbb F_2$. The boundary of a positive-dimensional cell is the sum of its facets, and the boundary of a vertex is zero. Taking boundary twice gives zero since each codimension-two subface occurs twice. Write $*$ for the involution on the cube or the labels.

Take as target simplices all nonempty sets of signed indices containing no opposite pair. A simplex of size $k+1$ has dimension $k$. Assume the claim fails. We recursively assign to every $k$-face $F$ a target $k$-chain $C(F)$ supported on $L(F)$, respecting opposites and satisfying $\partial C(F)=C(\partial F)$. Extend the assignment linearly.

* At a vertex choose one label, with opposite choices at opposite vertices.
* Suppose $k>0$. The already assigned boundary $Z=C(\partial F)$ is a cycle. For $k=1$ its number of vertices counted with coefficients is even.
* If $L(F)\ne-L(F)$, take $a\in L(F)$ whose opposite is absent. Cone $Z$ to $a$, adjoining $a$ to each simplex and sending any simplex already containing $a$ to zero. This stays inside the target. Its boundary is $Z$ by the cone identity, using evenness in dimension zero. Make the opposite choice on the opposite face.
* If $L(F)=-L(F)$, it consists of fewer than $k$ pairs by assumption. No simplex supported there can have $k$ vertices. Thus the $(k-1)$-chain $Z$ is already zero. Assign zero to $F$. This includes the full cube.

## The parity contradiction

Fix orders of cube coordinates and target indices. For $0\le j<n$, let $H_j$ be the sum of the $j$-faces whose fixed coordinates, in order, have alternating signs starting with plus. Then $H_0$ is one vertex, $\partial H_j=H_{j-1}+*H_{j-1}$ for $1\le j<n$, and $\partial Q=H_{n-1}+*H_{n-1}$ for the full cube $Q$.

To check the middle identity, count deletions of one fixed sign that leave an alternating word starting with plus. An alternating word admits exactly one such deletion. A nonalternating word admits zero or two, since a repeated adjacent pair must be repaired by deleting one of its identical letters.

Let $P_j$ count, modulo two, the target $j$-simplices in a chain whose signs in index order alternate starting with plus. The same deletion count gives

$$
P_{j-1}(\partial Z)=P_j(Z)+P_j(*Z)
$$

for every target $j$-chain with $j\ge1$. Put $Z_j=C(H_j)$. Then $P_0(Z_0)+P_0(*Z_0)=1$. The boundary identities propagate this value through dimension $n-1$. But $Z_{n-1}+*Z_{n-1}=\partial C(Q)=0$, a contradiction. This proves the face lemma.

## From the lemma to discrepancy

Suppose every signing fails. Label that vertex by all signed violations, using $+i$ for load greater than $B$ and $-i$ for load less than $-B$. These labels satisfy the hypotheses. On a face with $k$ free coordinates $S$, each paired row has loads differing by more than $2B$ between two vertices. Only free signs can change. Therefore

$$
B<\sum_{j\in S}|A_{ij}|.
$$

The face lemma gives at least $k$ such rows, whereas the sum of all their free masses is bounded by $kB$. This is impossible. Empty dimensions are immediate.

## Sharpness for three-sparse columns

Cauchy–Schwarz gives $\|A_{\cdot j}\|_1\le\sqrt3\|A_{\cdot j}\|_2$. For equality in the worst case take the seven cyclic translates of $\{0,1,3\}$ modulo seven as rows, with incidence weight $1/\sqrt3$. Each column has exactly three entries. Each pair of points lies in one row because the six ordered differences are all distinct. If there were no monochromatic row then every row would contain exactly one same-color pair. That gives seven such pairs, while even a split of sizes three and four gives nine. Thus every signing gives a row of magnitude $\sqrt3$.

## Lean correspondence

The implementation uses the dual calculation over **ZMod 2**. Parity.lean proves the cubical obstruction by eliminating a cochain in increasing face dimension against a reference flag. Target.lean constructs complementary simplex tests by recursion and proves the cone identity. Carrier.lean evaluates target tests on the recursively constructed chains and proves Cube.noCover. Column.lean constructs the violation labels and proves Cube.absoluteColumn, Cube.threeSparse and Cube.sharp. Three.lean supplies the column norm inequality, finite mass count and Fano witness. The earlier one-hub sweep is unnecessary for these proofs.

The finite checks in cube_test.py independently search for a face with the stated property and test the discrepancy consequence. Their exponential search is not a polynomial-time signing algorithm.
