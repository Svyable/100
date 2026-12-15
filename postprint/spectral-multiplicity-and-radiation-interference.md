# Spectral multiplicity and nonclassical source interference at fixed radiation-energy statistics

**Project 100 research manuscript — 2026-11-28.** Unrefereed candidate result; not a published or accepted postprint despite the directory name. Source: user-supplied four-branch theorem and [intake #436](https://github.com/Svyable/100/issues/436). No author list or publication claim assigned.

## Abstract

For conditional coherent emission into a free bosonic field, we characterize when complete equality of the emitted-energy probability law is compatible with a source dephasing channel outside the convex hull of diagonal unitary channels. For a separable one-particle Hilbert space with a nonnegative self-adjoint Hamiltonian having no zero eigenvectors, such families exist exactly when the source has at least four branches and the one-particle Hamiltonian has a spectral multiplicity of at least two on a set of positive spectral measure. The finite-dimensional case is precisely frequency degeneracy, regardless of rational relations among frequencies. We give an elementary separating inequality, an explicit two-mode family, and an exact rational certificate of a negative witness at nonzero emission strength. An identical construction on smooth, nonzero-frequency gravitational polarization wave packets has matching full energy distributions and zero permanent linearized displacement memory. Equal mode-resolved intensities and common real quadratures instead admit exact Poisson and Gaussian phase simulations. An additional orthogonal degenerate mode suffices to lift arbitrary finite coherent-state obstructions to a common intensity sphere. These statements concern free radiative modes and the specified classical phase null; conserved source dynamics and nonlinear gravity are not established.

## 1. Model, notation and main classification

Let $\mathcal H$ be a nonzero separable complex Hilbert space, with one-particle energy operator $h\ge 0$ self-adjoint and $\ker h=0$. The field is bosonic Fock space over $\mathcal H$, with vacuum-subtracted free energy $d\Gamma(h)$. A controlled emission associates each source branch $a=0,\dots,d-1$ with the normalized coherent vector $|\alpha_a\rangle$, $\alpha_a\in\mathcal H$. Define
$$G_{ab}=\exp[-(\|\alpha_a\|^2+\|\alpha_b\|^2)/2+\langle\alpha_a,\alpha_b\rangle].$$
Let $\mathcal C_d=\operatorname{conv}\{(\bar u_a u_b)_{ab}: |u_a|=1\}$; this compact set is exactly the classical joint-phase null. No restriction on correlations between the phases is imposed. In the branch basis the reduced source density matrix is multiplied entrywise by $\overline G$ under this Gram convention; conjugation preserves the null, and phase-sensitive tomography of the source reconstructs $G$. The witness below uses a fixed phase gauge.

**Theorem 1 (spectral multiplicity criterion).** There exist $d$ coherent vectors whose full $d\Gamma(h)$ probability distributions coincide and whose Gram matrix lies outside $\mathcal C_d$ if and only if $d\ge 4$ and the spectral multiplicity of $h$ is at least two on a set of positive measure in a scalar spectral representation.

**Proof.** Write the scalar spectral measure of each displacement as $\nu_a(B)=\langle\alpha_a,P_h(B)\alpha_a\rangle$. This finite measure has no mass at zero. The coherent-state Fock expansion, or second quantization of $e^{ish}$, gives
$$\chi_a(s)=\langle\alpha_a|e^{is d\Gamma(h)}|\alpha_a\rangle
=\exp\left[\int_{(0,\infty)}(e^{isE}-1)\,d\nu_a(E)\right].$$
Equality of energy laws implies equality of the continuous exponents (their difference is in $2\pi i\mathbb Z$ and vanishes at zero). For $\eta=\nu_a-\nu_b$, this means the Fourier transform of $\eta$ is the constant $\eta(\mathbb R)$. Uniqueness of Fourier transforms of finite signed measures implies $\eta=\eta(\mathbb R)\delta_0$, and absence of zero mass forces $\eta=0$. Conversely equal spectral measures give equal laws. This step does not require finite expected energy.

If the spectral multiplicity is one almost everywhere, the spectral theorem represents $\mathcal H$ as $L^2(\mu)$ and $h$ as multiplication by $E$. Equality of the measures $|\alpha_a(E)|^2d\mu(E)$ implies a common modulus $r(E)$ almost everywhere. Write $\alpha_a(E)=r(E)e^{i\theta_a(E)}$, choosing measurable phases arbitrarily on the common zero set. Draw a Poisson random measure $N$ of finite intensity $r^2d\mu$, and put $\phi_a=\int\theta_a\,dN$ (finite sum almost surely). The Poisson exponential formula gives
$$\mathbb E e^{i(\phi_b-\phi_a)}
=\exp\int r^2(E)(e^{i(\theta_b-\theta_a)}-1)d\mu(E)=G_{ab}.$$
Thus a multiplicity-one Hamiltonian cannot support the desired obstruction. The established rank argument in Section 2 excludes $d\le3$ independently of the Hamiltonian.

Conversely, on a positive-measure set of multiplicity at least two, take a scalar function $f$ supported there with $\int |f|^2d\mu=1$. It may be chosen supported at bounded positive energies, so the coherent states have finite mean energy. The spectral direct integral supplies two orthogonal measurable fiber coordinates there. Set $\alpha_a(E)=\sqrt t f(E)(z_a,r_a,0,\ldots)$ using the explicit four-branch construction below. Their spectral measures are all $tR^2|f|^2d\mu$. Their inner products are precisely those of the discrete example, so the certified witness remains negative. If $d>4$, duplicate any existing branch. The four-branch principal submatrix excludes a full joint phase model. This proves both directions. $\square$

In a finite oscillator spectrum, multiplicity means an exactly repeated positive frequency (or energy $\hbar\omega$). Resonant sums of distinct frequencies do not replace this requirement. The no-zero-eigenvector hypothesis matters: an unobserved zero-energy subspace can carry displacements without changing the energy distribution. The theorem is an existence classification, not a characterization of every Gram matrix produced in the degenerate case.

## 2. Established convex and Poisson boundaries

For normalized conditional coherent radiation vectors e_a = |alpha_a>, G_ab = <e_a|e_b> = exp[-(||alpha_a||²+||alpha_b||²)/2 + <alpha_a,alpha_b>]. A classical phase model means G_ab = E(conj(u_a)u_b), |u_a|=1, arbitrary joint law. This set C_d is the compact convex hull of rank-one correlation matrices. It is invariant under branch rephasing. The witness below is evaluated in a fixed calibrated gauge (G_0a positive in the example); its value itself is not gauge-invariant. Pairwise phase-sensitive tomography suffices; no genuine fourth-order interference claim.

For d<=3, any rank-r extreme correlation matrix has r²<=d: if r²>d, a nonzero Hermitian H orthogonal to all v_a v_a* permits positive I±epsilon H perturbations with diagonal unchanged; spanning vectors ensure distinct Gram matrices. Hence extremes have rank one. This is established correlation-matrix theory, not novel.

If all mode intensities are equal separately across branches, write alpha_aj = r_j exp(i theta_aj). Independent N_j~Poisson(r_j²) and phi_a=sum_j N_j theta_aj reproduce the overlap exactly. One mode with identical energy statistics is a special case.

## 3. Explicit separating inequality and minimal example

For scalar unit phases rotate u_0 to 1, x=u_1-1, b=u_2-2u_1+1, c=u_3-1-i x. Let s=|x|<=2, Re x=-s²/2. If s>=1/2, |b|>=|1+2x|-1=2s²/(|1+2x|+1)>=s²/2>=s/4 (denominator <=4 by triangle bound |2u_1-1|<=3). If s<=1/2, |Im x|=s sqrt(1-s²/4), so |c|>=|2 Im x-s²|/(|1+ix|+1)>=(2|Im x|-s²)/(2+s)>=s/4 (use sqrt(15/16)>3/4). Thus |b|²+|c|²>=|x|²/16.

Apply the same linear combinations to field vectors. W=||b||²+||c||²-||x||²/16 >=0 for all G in C_4, by averaging. Set z=(0,1,2,i), R=32, r_a=sqrt(R²-|z_a|²), alpha_a=sqrt(t)(z_a,r_a). All branch total occupations Poisson(tR²), hence equal full energy distribution for degenerate modes. Positive frequency with no zero-frequency field change means identical zero linearized displacement memory in the stipulated model. Common displacement of second mode by -sqrt(t)R introduces no branch phase (real displacement and real second amplitude). Put d_a=r_a-R, d_0=0,d_3=d_1, |d_1|<=1/R, |d_2|<=4/R. W(0)=0; derivative from one-particle sector:
W'(0)=|d_2-2d_1|²+2|d_1|²-(1+|d_1|²)/16 <=38/R²-1/16=-26/1024.
Original t=10^-5 certificate follows from |K_ab|<9 and sum |A_ab|<28, where K is displaced overlap exponent and A is the witness coefficient matrix. Taylor remainder <=28*(81t²/2)*exp(9t)<1200t², less than (26/1024)t.

## 4. Exact finite-strength certificate

At t=7/1000, W< -205/10^6, a rigorous bound. Floating cross-check W≈-0.000206867893927, versus -0.000000610016286 at original t. Not claimed optimal.

Let x=(-1,1,0,0), b=(1,-2,1,0), c=(-1+i,-i,0,1), A_ab=conj(b_a)b_b+conj(c_a)c_b-conj(x_a)x_b/16. Set rational dtilde=(0,-15628817/10^9,-62561155/10^9,-15628817/10^9). Squaring R+dtilde±10^-9 gives strict bounds on each exact d; both absolute values <1/10. K_ab=conj(z_a)z_b-(|z_a|²+|z_b|²)/2-(d_a-d_b)²/2. Ktilde replaces d by dtilde. Then |K-Ktilde|<10^-8 and |K|,|Ktilde|<4 (check squared magnitudes with rationals). Sum |A_ab|<28 (bound each modulus above with a rational ceiling at 10^-6 resolution). Let P=Re sum_ab A_ab sum_{n=0}^3 (t Ktilde_ab)^n/n!. Exact rational checks give P<-2068/10^7. Difference |W-P| <= 28*(t*10^-8+(4t)^4/24)/(1-4t), using integral difference bound and exponential Taylor tail, e^(4t)<=1/(1-4t). This is <7.4e-7. Thus W<-205/10^6. Executed Python Fraction checks: P≈-0.000206871025518, error bound≈7.397722908e-7, coefficient upper bound 26.909536. t=0 control exactly zero. Reproducer below.

## 5. Finite-mode specialization

For finitely many strictly positive frequency modes, an equal-total-energy coherent-state nonclassical phase family exists **iff d>=4 and at least one frequency has multiplicity >=2**. Proof: group distinct frequencies omega_j and total intensities lambda_aj=sum_{k:omega_k=omega_j}|alpha_ak|². Energy characteristic function chi_a(s)=exp(sum_j lambda_aj (exp(i s hbar omega_j)-1)). Equal chi implies equal continuous logs (difference in 2pi i Z, vanishes at 0). Linear independence of exponentials at the distinct frequencies including 0 forces lambda_aj independent of a. This does not require rational independence of frequencies. If each frequency is nondegenerate, individual intensities match, so the Poisson phase model applies. Necessity of d>=4 is known. Sufficiency: embed the example in any degenerate pair, all other modes vacuum; duplicate branches if d>4. This classifies existence within the stipulated model, not each individual equal-energy family.

## 6. Universal equal-energy embedding and Gaussian boundary

Given any finite family of m frequency-degenerate coherent amplitudes alpha_a with G outside C_d, append real component sqrt(R²-||alpha_a||²) for R>max||alpha_a||. Every squared norm becomes R². After common real displacement -R the extra component tends to zero, so G_R converges to G. Since C_d is closed, finite sufficiently large R preserves exclusion. One extra degenerate mode suffices (not a claim of optimality for every family).

For real-quadrature displacements h_a, overlap exp(-||h_a-h_b||²/2) is the characteristic function of a standard real Gaussian Z projected along h_b-h_a. This excludes any blanket claim that leading soft displacements themselves necessarily produce the obstruction.

## 7. Application to normalizable gravitational wave packets

Choose a smooth normalized common momentum profile f supported in a compact region away from zero frequency and in a polarization chart. Define alpha_{a,+}(k)=sqrt(t) z_a f(k), alpha_{a,cross}(k)=sqrt(t) r_a f(k). The two normalized orthogonal wave-packet modes retain the exact overlap and witness. Full free-field energy characteristic function = exp[tR² integral |f(k)|²(exp(i s hbar omega(k))-1) d³k] (one-particle measure consistently normalized); follows from the coherent-state Fock expansion, hence exact equality beyond single-frequency idealization. Smooth spectral support away from zero makes the corresponding free radiative linearized waveform vanish at early and late retarded times; no permanent linearized displacement memory. This statement concerns the free radiative sector and not a conserved matter source or nonlinear constraint sector.

The polarization-summed spectral intensity is identical pointwise in k. This supports an investigation of angular flux but does not itself establish equality of nonlinear memory observables or all flux correlations. Do not infer full nonlinear memory, BMS charge equivalence, black-hole evaporation, or exclusion of all classical/hybrid gravity models. Conditional source displacement is assumed; conserved stress-energy source, recoil, backreaction and energy accounting not derived.

## 8. Operational implications and robustness

Take a second family with every branch emitting the *same* coherent vector as branch zero of the example. Its full energy law and linearized displacement memory agree with those of the obstructing family, while its Gram matrix is the all-ones matrix, in the classical phase set. Thus these radiation observables cannot decide whether the source's interference is classically phase-simulable, even in the stipulated coherent-state class. This comparison is stronger than merely observing that distinct polarizations can have equal energy.

For uniform branch prior the energy outcome carries zero mutual information about the branch. The stipulated zero-frequency memory sector is identical and likewise carries none. The radiation ensemble consists of distinct pure coherent states, so its Holevo information is positive and equals the entropy of the normalized Gram matrix $G/d$ (their nonzero eigenvalues coincide). This is not a claim that the entire Holevo quantity is obtainable in one measurement, nor that positive Holevo information alone witnesses nonclassical dephasing.

The certified witness margin also gives a simple sufficient error tolerance: if every reconstructed Gram entry has absolute error at most $\epsilon$, then $|\Delta W|<28\epsilon$. For the stronger example, $\epsilon<205/(28\cdot10^6)$ suffices to preserve a negative witness in the calibrated gauge. This is a deterministic entrywise bound, not a sample complexity or experimental noise analysis.

## 9. Prior art and novelty boundaries

- Li & Tam (1994), https://doi.org/10.1137/S0895479892240683 — rank criterion/extreme correlation matrices.
- Buscemi, Chiribella & D'Ariano (2005), https://arxiv.org/abs/quant-ph/0504195 — classical feedback/decoherence dimension boundary.
- Helm & Strunz (2009), https://doi.org/10.1103/PhysRevA.80.042108 — four-dimensional non-random-unitary dephasing.
- Helm et al. (2011), https://doi.org/10.1103/PhysRevA.83.042103 and https://arxiv.org/abs/1012.4685 — coherent-state environment realization of Markov dephasing, critical direct precursor.
- Fagnola et al. (2019), https://arxiv.org/abs/1811.11784 — classical Markov dilations, circle/line spectra and Hamiltonian obstruction, building on Kümmerer–Maassen. Continuous-time classical dilation versus fixed-strength phase ensemble must not be conflated.
- Harris et al. (2018), https://arxiv.org/abs/1807.06491 — exact mixed-unitary Schur multiplier convex hull characterization.
- Chen et al. (2019), https://doi.org/10.1038/s41467-019-11502-4 — classical simulation of pure dephasing.
- Strominger & Zhiboedov (2016), https://doi.org/10.1007/JHEP01(2016)086 — displacement memory, soft factors and flux.
- Carney et al. (2017), https://arxiv.org/abs/1706.03782 — infrared information.
- Carney, Domcke & Rodd (2024), https://doi.org/10.1103/PhysRevD.109.044009 — limits of graviton quantization tests.

Targeted searches did not identify the exact equal-energy spectral multiplicity existence criterion, specific affine witness, or matching wave-packet extension. Search is not exhaustive and several sources were compared at abstract level, not full text. The strongest candidate originality is the constrained classification and explicit finite-strength certificate; general dephasing phenomenon, Gaussian/Poisson characteristic functions and dimension threshold are known. No historical priority claim.

## 10. Reproduction, scope and review

Run `python3 postprint/verify_equal_energy_witness.py` from the repository root. Expected first line: `PASS: exact W(7/1000)<-205/1000000; zero control PASS`. The rational arithmetic checks were executed in the originating session; no independent specialist or proof-assistant acceptance is claimed. The spectral multiplicity generalization in Section 1 is a new author-side deduction beyond issue #436 and needs independent audit, particularly for the direct-integral and Fourier uniqueness arguments.

Candidate novelty is concentrated in the precise fixed-energy spectral multiplicity criterion, explicit quantitative witness, and equal-energy embedding. The known dimension threshold, coherent-state realization of dephasing, and Poisson/Gaussian identities are supporting tools. No exhaustive priority search has been completed; the word “postprint” is a repository folder label, not evidence of publication. No active problem, evidence state, or solved archive is changed. Further work: audit full texts, derive conserved stress-energy source dynamics, and investigate nonlinear memory separately.
