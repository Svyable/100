# Project 100 — M002 Dossier: Generalized Riemann Hypothesis (Dirichlet L-functions)

**Status:** `needs_review` (RANKED.md: rank 51, score 72). **Not closed as a human-understood result.**
**Written:** 2026-12-08. **Home:** `research/M002_GRH.md` in `Svyable/100`.
**Companion record:** `data/grh_dependency_audit.json` (as_of 2026-12-08) already records this verification; M002 there is `pending_scope_audit`, `project_replayed: false`, `project_independently_reviewed: false`. This dossier is the human-readable companion to that audit. The audit was bumped 2026-12-08 to record the compact edition (Nov 25) and this dossier.

## Claim

M002 (Generalized Riemann Hypothesis) as Project 100 scores it is the Dirichlet case: for every modulus `N ≥ 1` and every Dirichlet character `χ` mod `N`, every zero of `L(χ, s)` with `0 < Re s < 1` has `Re s = 1/2`. Equivalently, the nonvanishing form used by the Dec 7 PDF: `L(χ, s) ≠ 0` whenever `Re s > 1/2` (except the pole at `s = 1` for the principal character).

## What happened — the Nov 20 archive (machine-verified, not merely claimed)

On 2026-11-20 Levent Alpöge (Anthropic, with Claude) released a Lean proof of RH and of GRH for Dirichlet L-functions: **175,187 files, 17,374,215 lines** (15,531,759 code lines), Lean v4.33.1, Mathlib v4.33.1, announced at `alpo.ge/remark.pdf`. Source archive `lean.tar.gz` (14 parts, 239,275,554 bytes, sha256 `9631b4f0…c7fc`); mirror `Deicyde/riemann-hypothesis`, byte-identical apart from Comparator files.

### Verification (read firsthand, 2026-12-08)

**Andrew Sutherland (MIT), verification page** — https://math.mit.edu/~drew/grh/ (checks run with Claude Code; page last updated 2026-11-27). What it asserts, verbatim in substance:

- All 175,187 modules compile with zero errors (finished 16:43:21 UTC, Nov 20).
- `#print axioms` for the five headline theorems: `propext`, `Classical.choice`, `Quot.sound` only.
- Every module replayed through the Lean kernel (`leanchecker`: 175,187/175,187, zero rejections).
- Two independently written kernels accept the full export: **nanoda** (Rust, exit 0, 27m42s on 80 threads) and **con-leche** (1,468,418 declarations accepted in `--verified` mode); **lean4lean** accepts every compiled module (175,187/175,187; five needed a raised step limit).
- **con-leche `--compare`** and **con-ron `--compare`** (independent implementations of Comparator's statement matching) each confirm all five theorems against the challenge.
- Independent sandboxed `lake build` on a separate machine reproduces the export **byte for byte** (61,570,595,788 bytes, sha256 `5ea74b91…244e`).
- **Comparator v4.33.0**: "Your solution is okay!"; **Lean paranoid kernel** accepts the full export; **`lake comparator` (Lean v4.36.0)**: "Your solution is okay!".
- One non-determinism note: a single module compiles to two byte-different outputs under parallel elaboration (bound-variable name race, Lean issue #15498, fixed in v4.36.0); the export is unaffected and the name does not occur in it.
- Scope stated on the page: "GRH here means Dirichlet L-functions: all moduli and all characters. Dedekind zeta functions, Hecke L-functions and automorphic L-functions in general are not among the statements that were checked."
- Caveat stated on the page: "A passing check shows that the formal statements, as written in Lean against Mathlib's definitions, follow from the three standard axioms according to the kernels used. It relies on those kernels and on Mathlib's definitions being what they are intended to be."

**Joint certification — Lean FRO + Mathlib Initiative** (primary source read firsthand): https://leanprover-community.github.io/blog/posts/riemann-hypothesis/ — "We have full confidence that Alpöge's proof of the Riemann Hypothesis is correct, and we congratulate him on this achievement. … We hereby certify that both the statement and the proof of the Riemann Hypothesis are correct." All four Xena criteria (Nov 12, 2026) satisfied: statement vetted as Mathlib's `RiemannHypothesis`; library compiles without errors (dozens of independent reproductions); statement matched by comparator and con-leche `--compare`; exported proof checked by Lean's official kernel, con-leche, con-ron, and independent third-party checkers on an inert export. (Corroborated by Scientific American, Nov 21, and The Decoder, Nov 22.)

**Community cleanup — `lsernau/grh-lean` (Nov 25), verified firsthand by source inspection** (cloned to `~/workspace/grh-lean-check`; no build was run — see caveats):
- README: "A Lean 4 proof of the Riemann Hypothesis and of the Generalized Riemann Hypothesis for Dirichlet L-functions, built on Mathlib and using only the axioms `propext`, `Classical.choice` and `Quot.sound`." Shorter rewriting by Anthropic colleagues + Claude; two editions, `grh/` ~300,000 lines and `grh-compact/` ~76,000 lines; Lean v4.35.0, Mathlib `56a00585`; Apache 2.0.
- `grh-compact/src/Main.lean`: `theorem LFunction_ne_zero_of_half_lt_re : DirichletLNonvanishingRightOfHalf := New.grh` — a real proof term, not a sorry.
- Sorry audit (grep): the only `sorry` in either edition is in `Challenge.lean` — the five theorem stubs, by design ("Nothing imports `Challenge.lean`, and `lake build` does not build it"). **No `sorry` in any `src/` file.** The `admit` hits are English prose ("admits a cutoff"), not tactics.
- `grh-compact/README.md` "Checks": "Every file in `src` compiles with the pinned Lean and Mathlib, without errors or `sorry`, and was replayed through the kernel of Lean. … all five depend only on the three axioms above. … We ran Comparator v4.35.0 on this folder … and it accepted the proofs."
- The repo has **no GitHub Actions** (0 workflow runs) — its verification claims rest on the README's Checks section, not CI. **I did not re-run `#print axioms` locally**: the clone failed an execution-risk check (no builds/runs from cloned content), and a build needs 1–2 hours on 12 cores with 24 GB RAM, beyond this cell. The axiom claim for the compact edition is therefore verified-by-source-inspection + the repo's own stated checks, not by a local replay.

### The five verified theorems (Sutherland page, exact statements)

1. `riemannHypothesis` — Mathlib's `RiemannHypothesis`.
2. `riemannZeta_eq_zero_re` — every non-trivial zero of ζ has Re s = 1/2.
3. **`LFunction_ne_zero_of_half_lt_re`** — `∀ (N : ℕ) [NeZero N] (χ : DirichletCharacter ℂ N) (s : ℂ), 1/2 < s.re → (χ ≠ 1 ∨ s ≠ 1) → DirichletCharacter.LFunction χ s ≠ 0`.
4. `LFunction_eq_zero_re` — zeros in the critical strip lie on the critical line, all Dirichlet L-functions.
5. `LFunction_eq_zero_re_of_isPrimitive` — same for primitive characters (the usual GRH form).

## The Dec 7 PDF ("Generalizing The Generalized Riemann Hypothesis", "Critical Amnesia Theorem")

Read firsthand 2026-12-08 (`~/workspace/user/files/Generalizing_The_Generalized_Riemann_Hypothesis.pdf`).

- **What it is:** a correct conditional derivation, in two parts. (1) "Critical Amnesia Theorem" (Theorem 1): an elementary equivalence — for a multiset `S` closed under the reflection involution `τ_a(z) = 2a − z`, the statements "every `z ∈ S` has `Re z = a`", "every `z` is fixed by `τ_a`", and two norm identities for finite "histories" are all equivalent. The proof is short algebra and checks out; it is essentially a restatement of what "on the line" means. (2) Specialization to ζ: with `S` = nontrivial zeros, `a = 1/2`, `τ(ρ) = 1 − ρ` (closure from the functional equation + conjugation symmetry), Alpöge's nonvanishing theorem gives `Re ρ ≤ 1/2` for every zero, reflection gives `Re ρ ≥ 1/2`, hence `Re ρ = 1/2`. That is the standard nonvanishing + reflection argument for RH.
- **What it is not:** a new proof. Its Theorem 2 *is* Alpöge's nonvanishing theorem (`LFunction_ne_zero_of_half_lt_re`), introduced with the words **"We use this result as an intrinsic fact."** It assumes exactly the hard part, and the bridge it builds already exists inside Alpöge's own archive (`rhOfAll` / `rh_of_every`). **No new formalization work is needed from the PDF.**
- **Title overpromises:** despite "Generalizing The Generalized Riemann Hypothesis", the derivation as written covers ζ (the character mod 1). The same argument extends to Dirichlet L-functions via their functional equations, but that extension is not carried out in the paper.
- **Provenance:** author anonymous (`wire.zero209@passmail.net`, ORCID `0009-0001-7225-4558`). Do not treat as authoritative. Its value is as human-readable packaging of the implication, with the dependency made explicit: **the PDF's derivation depends on Alpöge's nonvanishing theorem; the nonvanishing theorem is the machine-verified part.**
- **Pointer toward human understanding:** the paper cites M. Jaswal, *The Riemann hypothesis for Dirichlet L-functions [after Levent Alpöge]*, Theorem 1.1(b), as corresponding to `LFunction_ne_zero_of_half_lt_re` in `Main.lean`. A human survey "after Alpöge" exists, at least as a citation — not independently verified here; worth checking as the first step toward a human-readable account of the proof.

## Dependency — why M002 is NOT closed as a human-understood result

Per Project 100 evidence standards (claim, dependency, why it doesn't close):

| Question | Answer |
|---|---|
| Claim | GRH for Dirichlet L-functions, machine-proved in Lean (Nov 20 archive; compact rewrite Nov 25). |
| Dependency | Everything rests on (a) the Lean kernels + con-leche/con-ron/nanoda/lean4lean being sound, (b) Mathlib's definitions (`riemannZeta`, `DirichletCharacter.LFunction`, `IsPrimitive`) meaning what they are intended to mean, (c) the comparator statement-matching being correct. All of (a)–(c) were independently cross-checked (see verification section), but the chain is still machine trust, not human understanding. |
| Human read | **No mathematician has read the full argument end-to-end.** The compact edition's own README: "The proof has passed machine checks only. No mathematician has read it through, and no paper comes with it." The 17M-line original is, as a human artifact, unread. |
| Clay status | Clay Mathematics Institute still lists RH unsolved. A machine certificate is not the Clay prize, and no human survey of the proof exists for the mathematical community to accept. |
| Scope | Dirichlet L-functions only. Dedekind zeta, Hecke, Artin, and general automorphic L-functions are **not** covered (Sutherland page; `grh_dependency_audit.json` `other_families_not_covered`). Any M002 consequence that needs a stronger family is blocked, exactly as the audit triages C12–C17. |
| M001 vs M002 | M001 (RH, rank 90, `official_open`) is the ζ special case and is covered by the same archive (`riemannHypothesis`). M002 (rank 51, `needs_review`) is the Dirichlet generalization, covered by theorems 3–5 above. Both are machine-verified; neither is human-understood. |

**Bottom line:** M002 is certified, not understood. The correct Project 100 status is: external machine proof exists and passes every independent kernel/comparator check; the project itself has not replayed it (`project_replayed: false`) and no human has reviewed it (`project_independently_reviewed: false`). Closing M002 in the Project 100 sense requires either a human-readable proof/survey or a project replay + statement-faithfulness audit — not another machine certificate.

## Adjacent opportunities (flag only — not in Sven's queue, no action authorized)

Per the erdosproblems.ai card for `LFunction_ne_zero_of_half_lt_re`:
- **Erdős 770** — Plasma AI's conditional claim: the theorem contains its hypothesis, so 770's argument is a pending partial claim.
- **Erdős 1204** — Granville's infinitely-many-Siegel-zeros hypothesis is false given the theorem.

Neither is in Sven's queue. No work authorized.

## Relevance boundary

This dossier is the **only** place the Nov 20 RH/GRH work touches Sven's lanes. It has **no relevance** to Erdős 460, 514, 1168, 1218, 1115, 114, 1103, or 881 — none of those use the nonvanishing theorem. The live race remains only Alpöge's Dec 7 statements (41 sorry-only Lean files, unverified); the SML-first triage stands.

## Sources

- Sutherland verification page: https://math.mit.edu/~drew/grh/ (read 2026-12-08)
- Lean FRO + Mathlib Initiative joint statement: https://leanprover-community.github.io/blog/posts/riemann-hypothesis/ (read 2026-12-08)
- Alpöge announcement: https://alpo.ge/remark.pdf (Nov 20, 2026)
- Compact edition: https://github.com/lsernau/grh-lean (cloned 2026-12-08; source-inspected, not built)
- Project 100 repo: `Svyable/100` — `RANKED.md` (M002 rank 51, score 72, `needs_review`), `data/grh_dependency_audit.json` (as_of 2026-11-21)
