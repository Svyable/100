# Sharp signing of real matrices with two nonzero entries per column

Research note for Svyable/100, issue 390. This is an author-side proof and formalization. Priority and independent human review remain unassessed.

## Statement

Let \(A\) be a finite real matrix. Assume that each column has at most two nonzero entries. Then

\[
  \min_{\varepsilon\in\{-1,1\}^n}
      \|A\varepsilon\|_\infty
  \ \le\ \max_j\sum_i |A_{ij}|.
\]

The empty cases use zero for the maximum of an empty family of nonnegative numbers. Equivalently, prescribe a common nonnegative column budget \(B\) and require every signed row load to be at most \(B\) in absolute value. In Lean this is Sharp.l1, with \(B=2c\). The assumptions in Sharp.OK are the bound on each single magnitude and each sum of magnitudes at two distinct rows, equivalent to the column budget under the support hypothesis.

For columns of Euclidean norm at most one, the sum of the two magnitudes is at most \(\sqrt2\) by \((u+v)^2\le 2(u^2+v^2)\). Thus the two-sparse Komlós bound is \(\sqrt2\). No sparsity condition on the rows is needed. All entries may have arbitrary signs, columns may be parallel, and arbitrary support graphs are allowed.

Both constants are sharp. The columns \((c,c)^T,(c,-c)^T\) give one row of absolute load \(2c\) for every signing, since the signs are equal or opposite. Take \(c=1/\sqrt2\) for Euclidean normalization. See Floating.tight for the scalar identity.

## Proof

Fix \(B=2c\ge 0\). Call an incidence heavy if its magnitude exceeds \(c\). Each column has at most one heavy incidence. Direct an edge from its heavy endpoint to its other nonzero endpoint whenever it has both. A source is a row with no incoming directed edge. Equivalently, for every column meeting the row, all other entries of the column have magnitude at most \(c\).

We induct on the number of available columns. Zero columns can always be given arbitrary signs. We prove two assertions together.

1. A signing with all row loads bounded by \(2c\) exists.
2. For any one designated source \(i\), a signing exists with the same bounds and the bound on row \(i\) improved to its largest entry magnitude, taken to be zero for an empty row.

The second assertion permits a different signing for each designated source. It does not require all sources to meet their improved bounds at once.

### Source reduction

Consider an active source \(i\). If it has a single incident column, remove that column. Sign the remainder by induction. At the other endpoint choose the removed column's sign to oppose the existing load. For nonnegative \(x,y\), \(|x-y|\le\max(x,y)\), so this is safe. The original source sees only that one column. A column with no second endpoint needs no adjustment.

Suppose instead that \(i\) meets at least two columns. Choose its two largest in magnitude, \(j,k\), with magnitudes \(a\ge b>0\). Choose \(\sigma\in\{-1,1\}\) so that
\[
 |A_{ij}+\sigma A_{ik}|=a-b.
\]
Replace the pair by one column whose entry at \(i\) is zero and whose other entries are \(A_{rj}+\sigma A_{rk}\). Each old column contributes at most one outside entry, of magnitude at most \(c\), because \(i\) is a source. If the two entries land in different rows they form a valid column. If they collide, the result is a singleton of magnitude at most \(2c\). Either way the new column satisfies the original bound.

The designated source remains a source, since the replacement does not touch it. Its remaining largest magnitude is at most \(b\). Apply the strengthened induction assertion there and lift the replacement sign \(s\) to signs \(s,\sigma s\). All other row loads are unchanged. The designated load is at most
\[
 b+(a-b)=a.
\]

This proves the improved assertion whenever a designated source has at least two entries. For zero or one entries, any signing meeting the ordinary assertion already satisfies the improved assertion there. Hence we need only finish the ordinary assertion in the absence of an active source.

### Heavy cycle reduction

If there are no active rows, we are done. Otherwise every active row receives a directed edge. Following incoming edges in the finite set of active rows produces a directed cycle. The Lean proof chooses a minimal nonempty subset closed under the chosen predecessor map. On this subset the map is a permutation. The argument works on all its cycles simultaneously. The selected columns are distinct because each heavy incidence has a unique owner.

Delete the selected cycle columns and sign the remainder by induction. Write \(r_i\) for the current load at a cycle row, \(a_i\) for the signed coefficient on its incoming column and \(b_i\) for that on its outgoing column. Then
\[
 |r_i|\le 2c,\qquad |a_i|\le c<|b_i|\le 2c.
\]
The two incidences on each selected column belong to consecutive cycle rows. Therefore the total of \(|a_i|+|b_i|\) over a cycle is at most \(2c\) times its length. There is a row with \(|a_i|+|b_i|\le 2c\).

At that row choose the outgoing sign against \(r_i\). Whatever incoming sign eventually arrives, the final absolute load is at most
\[
 \big||r_i|-|b_i|\big|+|a_i|
 \le \max(2c-|b_i|,|b_i|)+|a_i|
 \le 2c.
\]
Proceed around the cycle. Once the incoming sign is known, let \(x\) be the partial load including it. Then \(|x|\le 2c+|a_i|\). Choose the outgoing sign against \(x\). This leaves absolute load at most
\[
 \max(2c+|a_i|-|b_i|,|b_i|)\le 2c.
\]
The last sign is safe at the starting row. Rows outside the cycle see no change. This completes the induction.

### How the formal propagation avoids a traversal assumption

Sharp.propagate processes the outgoing incidences in nondecreasing order of their heavy magnitudes. If the incoming column is not yet signed, its heavy magnitude at its owner is at least as large as the current outgoing magnitude. The incoming column budget then gives \(|a_i|+|b_i|\le 2c\), so the sign can be chosen independently of that input. Ties obey the same inequality. This is the algebraic version of the starting-row argument.

## What to audit

- Sharp.komlos has only the real matrix, column support and squared norm bounds, and the specification of \(B\) as the nonnegative root of \(B^2=2\). The conclusion supplies one sign assignment for all rows.
- Check.lean restates the conclusion using Booleans and signed entry selection.
- The pairing proof needs the improved bound only at a single chosen source. It uses the ordinary induction assertion on strictly smaller support in the cycle case.
- The sharp proof uses Owner.liftPair, Owner.remote and related elementary lemmas, plus Hub.plus and Hub.reset. The older relaxed ownership bound and floating-variable theorem are not used to infer the sharp conclusion.
- The executable integer tests implement the construction separately. Their passing does not imply the universal theorem.
- This result concerns static existence. The earlier examples requiring many sign changes after a single insertion remain compatible with it.
