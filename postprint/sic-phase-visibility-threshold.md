# Exact classical-phase visibility thresholds for SIC Gram matrices

**Project 100 research manuscript — 2026-11-28.** Unrefereed candidate result; no historical priority or independent acceptance established. Source: [research dossier #435](https://github.com/Svyable/100/issues/435). Conditional on existence of a SIC in the specified dimension; not a solution to Zauner's conjecture (M092).

## Abstract

For a symmetric informationally complete family of \(d^2\) unit vectors in \(\mathbb C^d\), we determine exactly when its Gram matrix mixed radially with the identity is a convex combination of rank-one unimodular correlation matrices. The threshold is \(v_d=1-(\sqrt{d+1}-1)^2/d^2\). A projection witness provides the exclusion bound and an explicit \(d^2\)-atom phase distribution saturates it. We further prove uniqueness of the boundary phase projectors and weights (up to irrelevant common phase, ordering and repeated atoms), minimal ensemble cardinality, and the exact trace distance of the normalized SIC Gram matrix to the set of classical phase mixtures. The theorem concerns arbitrary correlated branch phases at a fixed channel, not a particular clock-noise process or all classical theories.

## 1. Statement

Let \(d\ge2\), \(N=d^2\), and let \(e_1,\ldots,e_N\in\mathbb C^d\) be unit representatives of a SIC, with \(|\langle e_i,e_j\rangle|^2=1/(d+1)\) for \(i\ne j\). Set \(E=[e_1\ \cdots\ e_N]\), \(C=E^\dagger E\), and
\[
\mathcal C_N=\operatorname{conv}\{uu^\dagger: u\in\mathbb C^N,\ |u_i|=1\}.
\]
The conjugated Gram convention yields the same membership conclusions. Let \(C_v=vC+(1-v)I_N\), \(0\le v\le1\), and \(P=C/d\).

**Theorem 1.** The following threshold is exact:
\[
 C_v\in\mathcal C_N\quad\Longleftrightarrow\quad v\le v_d,\qquad
 v_d=1-\frac{(\sqrt{d+1}-1)^2}{d^2}.
\]
The optimal classical acceptance of \(P\) on a uniform-input phase mixture is
\[
 b_d=\max_{X\in\mathcal C_N}\frac{\operatorname{Tr}(PX)}N
 =\frac{[1+(d^2-1)/\sqrt{d+1}]^2}{d^3}
 =v_d+\frac{1-v_d}{d}.
\]
The ideal normalized SIC Gram state \(C/N\) has acceptance one.

## 2. Frame identities from the SIC hypotheses

Put \(Q_i=e_ie_i^\dagger\). Their Hilbert–Schmidt Gram matrix has diagonal one and off-diagonal \(1/(d+1)\), hence is strictly positive definite. Therefore the \(Q_i\) form a basis of Hermitian matrices. Since \(\operatorname{Tr}(Q_j\sum_i Q_i)=1+(N-1)/(d+1)=d\), spanning implies \(\sum_i Q_i=dI_d\). Consequently \(EE^\dagger=dI_d\), \(C^2=dC\), and \(P\) is an orthogonal projector of rank \(d\).

For any Hermitian \(X\) the frame map obeys
\[
 S(X)=\sum_iQ_i\operatorname{Tr}(Q_iX)
 =\frac d{d+1}(X+\operatorname{Tr}(X)I_d).
\]
Indeed both sides agree on each \(Q_j\), using the first frame identity, and thus on their span. For a unit vector \(\psi\), write \(p_i=|\langle e_i,\psi\rangle|^2\). Applying the identities to \(\psi\psi^\dagger\) gives \(\sum_i p_i=d\), \(\sum_i p_i^2=2d/(d+1)\).

## 3. Sharp dual certificate

For a unimodular vector \(u\), \(\operatorname{Tr}(Puu^\dagger)/N=\|Eu\|^2/(Nd)\). Maximizing over phases, using duality of the Euclidean norm and independent phase alignment, gives
\[
 \max_{|u_i|=1}\|Eu\|=\max_{\|\psi\|=1}\sum_i|\langle e_i,\psi\rangle|.
\]
To bound the last sum, put \(t=1/\sqrt{d+1}\) and introduce
\[
 q(p)=t+\frac{p-t^2}{2t}-\frac{(p-t^2)^2}{2t(1+t)^2}.
\]
A direct factorization proves, for \(0\le r\le1\),
\[
 q(r^2)-r=\frac{(1-r)(r-t)^2(r+1+2t)}{2t(1+t)^2}\ge0.
\]
The two frame moments imply \(\sum_i q(p_i)\) is constant across unit \(\psi\). At \(\psi=e_j\) every summand saturates the inequality, with \(p_j=1\) and all other \(p_i=t^2\). Thus the maximum is exactly \(1+(N-1)t\). Squaring and dividing by \(Nd=d^3\) gives \(b_d\). Since the witness is linear, convexification cannot increase the maximum.

For the radial state,
\[
 \operatorname{Tr}(PC_v)/N=v+(1-v)/d
\]
because \(\operatorname{Tr}(PC)=N\) and \(\operatorname{Tr}P=d\). The classical ceiling therefore forces \(v\le (db_d-1)/(d-1)=v_d\), where the last equality follows by algebra with \(N=d^2\).

## 4. Matching primal certificate

Let \(s=\sqrt{d+1}\) and \(U=sC+(1-s)I_N\). Each entry of \(U\) has modulus one: diagonal entries equal one, off-diagonal magnitudes equal \(s/\sqrt{d+1}=1\). Its columns are therefore admissible phase vectors. From \(C^2=dC\),
\[
 UU^\dagger/N=\frac{s^2d+2s(1-s)}N C+\frac{(1-s)^2}N I_N
 =v_d C+(1-v_d)I_N.
\]
Choosing one column uniformly realizes the boundary as an explicit classical phase distribution. The identity \(I_N\) is itself a phase mixture, for example from independent uniform signs. Mixing the boundary ensemble with \(I_N\), with boundary weight \(v/v_d\), realizes every \(0\le v\le v_d\). Together with Section 3 this proves Theorem 1. \(\square\)

## 5. Equality, minimal support and distance

**Theorem 2.** At the threshold every phase-mixture representation uses precisely the \(N\) column projectors of \(U\), with uniform total weights, up to common phases, ordering and duplication of atoms. In particular the minimal number of atoms is \(N\).

**Proof.** Every phase projector in a boundary ensemble must saturate the witness almost surely. For a maximizing vector \(u\), take \(\psi=Eu/\|Eu\|\) in the duality argument. Equality in the polynomial bound forces each \(p_i\) to equal either \(1\) or \(t^2\). The first frame moment implies precisely one \(p_i=1\): if there are \(k\), then \(k+(N-k)/(d+1)=d\), so \(k=1\). Thus \(\psi\) equals some \(e_j\) up to phase. Since no overlap vanishes, equality in the triangle inequality fixes \(u_i\) to the phase of \(\langle e_i,e_j\rangle\), up to a common factor. These are exactly the entries of column \(j\) of \(U\).

The eigenvalues of \(U\) are \(sd+1-s\) on the range of \(C\) and \(1-s\) on its kernel, both nonzero. If the column projector weights are \(w_j\), conjugating the boundary identity \(U\operatorname{diag}(w)U^\dagger=UU^\dagger/N\) by \(U^{-1}\) gives \(w_j=1/N\). The boundary matrix has full rank \(N\), so fewer than \(N\) rank-one atoms cannot suffice. \(\square\)

**Corollary.** For trace distance \(D(\rho,\sigma)=\frac12\|\rho-\sigma\|_1\),
\[
 \min_{X\in\mathcal C_N} D(C/N,X/N)=1-b_d.
\]
Indeed the variational characterization of trace distance and the test \(P\) give the lower bound \(1-b_d\). The boundary state attains it since \(C_v/N\) is a mixture of \(C/N\) and \(I_N/N\), and \(D(C/N,I_N/N)=1-1/d\). Therefore its distance is \((1-v_d)(1-1/d)=1-b_d\). This is a distance of normalized Gram states, not an assertion about the diamond norm of the associated channels.

## 6. Examples and verification

| SIC dimension | Number of branches | Exact visibility threshold | Exact classical acceptance ceiling |
|---:|---:|---:|---:|
| 2 | 4 | \(\sqrt3/2\) | \((2+\sqrt3)/4\) |
| 3 | 9 | \(8/9\) | \(25/27\) |

For any dimension admitting a SIC, \(1-v_d=(\sqrt{d+1}-1)^2/d^2\sim1/d\). This asymptotic is conditional on SIC existence in the dimensions considered.

The originating dossier records exact SymPy checks for the tetrahedral qubit SIC and Hesse qutrit SIC: \(C^2=dC\), unimodularity of all entries of \(U\), the matrix identity in Section 4, the equality of the two expressions for \(b_d\), and the polynomial factorization. These were author-side checks; the algebraic proof here is not dependent on the examples. The companion verifier provides an independently reproducible symbolic calculation.

## 7. Prior art, scope and originality

- Li and Tam (1994), [A Note on Extreme Correlation Matrices](https://doi.org/10.1137/S0895479892240683): foundational extreme-correlation-matrix geometry.
- Helm and Strunz (2009), [Quantum decoherence of two qubits](https://doi.org/10.1103/PhysRevA.80.042108): four-dimensional dephasing beyond random unitary channels.
- Kayser, Luoma and Strunz (2015), [Geometric characterization of true quantum decoherence](https://doi.org/10.1103/PhysRevA.92.052117): directly relates SIC environments to geometric measures of genuinely quantum dephasing. The SIC–dephasing connection itself is prior art.
- Harris, Levene, Paulsen, Plosker and Rahaman (2018), [Schur multipliers and mixed unitary maps](https://arxiv.org/abs/1807.06491): phase-correlation convex hull characterization.
- Szymusiak, [Pure states of maximum uncertainty with respect to a given POVM](https://arxiv.org/abs/1701.01139): related SIC extremizers and interpolation techniques. No claim of novelty for these techniques.
- [Characterising extremal decoherence by quantum measurement incompatibility](https://arxiv.org/abs/2607.21169) (2026 preprint): closely related SIC decoherence geometry with a distinct compatibility measure; further comparison required.

The candidate-original content is the exact radial membership criterion, matching primal phase ensemble and dual witness, uniqueness and support cardinality at the boundary, and the attained normalized-Gram trace-distance formula. A focused search did not identify these exact formulas together, but is not exhaustive and some sources were examined at abstract level only. In particular a full-text comparison with Kayser et al. and related distances to random-unitary channels is essential before claiming historical novelty.

No existence theorem for SICs is proved, no gravity-specific dynamics is supplied, no relation to a unique scalar time-noise process is implied, and no Project 100 problem is marked solved or independently accepted. The result is a finite-dimensional statement about a specified phase ensemble and a fixed Schur channel.
