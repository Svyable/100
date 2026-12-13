# Project 100 — candidate research manuscripts

This directory is an editorial collection of unrefereed proof manuscripts, with statements, proofs, reproducibility material and explicit novelty boundaries. The name `postprint` is a repository convention; **none of these files is asserted to be an accepted journal postprint, independently accepted theorem or historically first result**.

## Initial collection: classical phase correlation geometry

| Manuscript | Strongest candidate-original contribution | Provenance |
|---|---|---|
| [Spectral multiplicity and nonclassical source interference at fixed radiation-energy statistics](spectral-multiplicity-and-radiation-interference.md) | Necessary and sufficient spectral multiplicity for an equal-energy coherent-state phase obstruction; four-branch witness, certified finite margin, equal-energy embedding, normalizable gravitational wave packets | [#436](https://github.com/Svyable/100/issues/436) |
| [Exact classical-phase visibility thresholds for SIC Gram matrices](sic-phase-visibility-threshold.md) | Exact white-noise boundary, matching phase ensemble and projection witness, unique minimum-support boundary decomposition, normalized-Gram trace distance | [#435](https://github.com/Svyable/100/issues/435) |

## Reproduce author-side checks

From the repository root:

```sh
python3 postprint/verify_equal_energy_witness.py
python3 postprint/verify_sic_phase_threshold.py  # requires SymPy
```

Expected: rational witness certificate at t=7/1000 with zero-strength control; exact SIC d=2 and d=3 matrix identities, polynomial factorization, and detection of an off-diagonal modulus mutation. These checks were run in the authoring session, not by an independent reviewer. The full repository regeneration and test suite could not run because the container cannot resolve github.com for a checkout.

## Review and inclusion standard

The two initial manuscripts organize related candidate results from the supplied proof and recent research dossiers, not an exhaustive novelty audit of the entire 100-target portfolio. Keep mathematical proof, numerical corroboration, literature comparison, and independent acceptance separate. Include a new manuscript only with explicit hypotheses, complete proof or checkable certificate, primary references, and an honest remaining scope. Historical priority requires a specialist prior-art audit. No active target, solved archive, evidence state, novelty ledger or independently accepted outcome changes merely because a manuscript is placed here.

The next review should check the spectral direct-integral generalization, witness error certificate, and SIC equality classification; compare full texts of Helm et al., Fagnola et al. and Kayser et al. This collection does not derive conserved gravitational source dynamics, resolve Zauner's conjecture, or settle nonlinear gravity or black-hole information.
