# Draft Insert: Machine-Checked Verification of Global Workspace & Integrated Information Properties

**Status:** merged into `cognitive-agent-llm.md` (§5.4, §6.5, §7, and References); also usable as a standalone companion note.
**Artifacts verified:** `../formal/` (Lean 4 `v4.36.0`, 17/17 build targets, zero `sorry`s, zero warnings) and `../organism/` (Elixir `1.19.2`, 40/40 ExUnit tests passing).

Each section below is marked with its intended insertion point in `cognitive-agent-llm.md`. Citations follow the manuscript's APA style; new reference entries are collected at the end.

---

## INSERT AS §5.4 — Formal Verification and Differential Cross-Checking

*(new subsection in §5 Evaluation and Observations, after §5.3 or after the `organism` ablation summary)*

Empirical ablation studies establish what happens across sampled worlds and random seeds, but they cannot establish *universal* architectural invariants—nor can they distinguish an accidental property of a benchmark distribution from a structural consequence of a theory. To bridge empirical simulation and theoretical guarantee, we paired our Elixir runtime (`organism/`) with a machine-checked formalization in the Lean 4 proof assistant (`formal/`, zero external axioms beyond Lean's core logic; de Moura & Ullrich, 2021).

### Methodology: Exact Formal Core + Differential Oracle

Because `Organism.Mind.step/2` is implemented as a pure, deterministic state-transition function, its core cognitive and metabolic mechanisms (`World.step`, `Workspace.broadcast`, `WorkingMemory.update`, `Motor.decide`, and `Metabolism`) admit a direct exact-arithmetic mirror in Lean 4 (`OrganismFormal/Model.lean`), representing continuous saliences and energies as scaled integers to eliminate floating-point ambiguity.

To ensure that proved theorems apply to the executable Elixir system rather than an idealized model that silently drifted from the code, we compile the Lean specification into a native binary (`organism-oracle`) and run automated **differential verification** inside Elixir's `ExUnit` test suite (`organism/test/organism/formal_crosscheck_test.exs`). Across `:sparse`, `:mixed`, and `:hazardous` worlds under both `:enabled` and `:disabled` conditions (>1,000 live simulation ticks), Elixir and the compiled Lean oracle agree **100% tick-for-tick** on ignition state, conscious ensemble size, working-memory hazard buffer, and motor action. Notably, differential testing proved its practical value immediately: on the first cross-check run, tick #508 (`:mixed`, seed 1) exposed a tie-ordering discrepancy (`<` vs. `≤`) in our Lean re-implementation of `Enum.sort_by` stability inside `Motor.flee`, which was corrected and re-verified.

### Machine-Checked Theorems

Table 1 summarizes the four theorem families proved without `sorry` in `OrganismFormal/Proofs.lean` and `OrganismFormal/IIT.lean`.

| Domain | Theorem(s) | Formal Guarantee | Relevance to Study |
| :--- | :--- | :--- | :--- |
| **GWT Safety & Ablation** | `decide_never_steps_into_avoid`, `decide_rests_when_all_neighbors_avoided`, `ablated_steps_into_known_hazard_while_intact_avoids` | Intact `Motor.decide` never moves onto any conscious or remembered hazard cell (resting if surrounded). Under `:disabled`, an explicit witness steps directly into a sensed adjacent hazard. | Mechanistically explains why intact organisms average ~0 hazard collisions while ablated organisms take repeated damage. |
| **Ablation Control Boundary** | `sparse_control_exact_equivalence`, `hazard_free_divergence_witness` | Gives exact sufficient conditions for `:enabled` and `:disabled` to match, *and* proves via counterexample that "hazard-free" alone is **not** sufficient for a tie. | Sharpens the control interpretation of `sparse` (see below). |
| **Reportability / Causal Cut** | `ablated_noninterference`, `intact_broadcast_is_causal_cut`, `intact_conscious_superset_of_ablated` | Under `:disabled`, non-focal stimuli have zero causal effect on memory or action. Under `:enabled`, `broadcast` is the exact causal bottleneck between perception and downstream systems. | Formalizes access-consciousness / reportability (Baars, 2002; Block, 1995; Anthropic, 2026). |
| **Metabolic Mortality & Capacity** | `wm_length_le_capacity`, `resolveEnergy_bounds`, `starvation_inevitable` | Working memory never exceeds `wm_capacity`; energy remains in `[0, max_energy]`; any organism with `tick_cost > 0` that never eats dies in at most `⌈energy₀ / tick_cost⌉` ticks. | Formally grounds the organism's mortality ("doing nothing is fatal"). |
| **IIT Recurrence & `Φ*` Separation** | `feedforward_phi_zero`, `recurrent_necessary_for_phi_pos`, `recurrentCopyLoop2_phi_pos`, `recurrentXorRing3_phi_pos`, `constant_action_independent`, `feedforward_maximal_coupling_zero_phi` | For *all* `n ≥ 2`, any acyclic (feedforward) binary causal system has exact Minimum Information Partition `Φ = 0`; `Φ > 0` requires recurrence. Yet a feedforward copy system (`Φ = 0`) achieves maximal binary `Φ* = 1.0` bit. | Formalizes Tononi's feedforward claim and proves why our empirical `Φ*` proxy is strictly weaker than IIT's `Φ`. |

---

## INSERT AS §6.5 — What Formal Verification Revealed Beyond Simulation

*(new subsection in §6 Discussion, immediately following §6.4 "Prescriptive and Descriptive Workspaces Converge")*

Formalizing the architecture in Lean 4 did more than certify expected invariants; it exposed three conceptual refinements that empirical runs alone would have left implicit.

### 1. Sharpening the `sparse` Control Claim

In the 100-seed ablation experiment (§6.4; `organism/REPLICATION.md`), the hazard-free `sparse` world produced a 100/100 tie between intact and ablated organisms—supporting the interpretation that the workspace confers no generic benefit when there are no hazards to integrate. However, attempting to prove "no hazards implies equivalence" in Lean 4 revealed a subtle boundary condition.

When energy drops below 40% (`hunger.salience > 0.6`), hunger outcompetes the food percept (`food.salience ≤ 0.6`). If food simultaneously lies within broadcast range (`dist ≤ 11`, where `food.salience ≥ 0.25 = broadcast_threshold`), an **intact** organism integrates the focal hunger drive with the co-broadcast food direction and moves toward food, whereas an **ablated** organism receives only the directionless hunger signal and falls back to blind exploration (`hazard_free_divergence_witness`). Reproducing this exact state in Elixir (`Organism.FormalCrosscheckTest`) confirmed the divergence in the live runtime (`:east` toward food vs. `:north` away from food, with zero hazards present).

Thus, the formal proof refines our claim: **a Global Workspace confers an advantage whenever *any* two distinct specialists must cooperate on the same tick**—not solely hunger-plus-hazard, but also internal drive (`hunger`) plus external spatial percept (`food`) when hunger dominates attention. The 100/100 tie in `sparse` occurred because, under that world's food density, either food won attention directly or remaining food had already fallen below `broadcast_threshold` before hunger took over.

### 2. Access Consciousness as Non-Interference and Causal Cut

To address the reportability probe proposed in §7 (Future Work #6; cf. Anthropic, 2026), we framed access consciousness information-theoretically via two non-interference theorems:

1. **Encapsulation under ablation (`ablated_noninterference`):** Under `:disabled`, arbitrarily mutating all non-winning stimuli leaves the broadcast, working memory, and motor decision strictly unchanged. Non-focal information is causally trapped inside its specialist—unreportable and unusable downstream.
2. **Workspace as causal cut (`intact_broadcast_is_causal_cut`):** Under `:enabled`, any two sensory states yielding the same `broadcast` induce identical working-memory updates and motor actions. The Global Workspace acts as the exact Markov bottleneck mediating perception and control, providing a prescriptive architectural analogue to the causally privileged J-space reported in language models (Anthropic, 2026).

### 3. Universal Proof of IIT's Feedforward Theorem and the Exact Gap Between `Φ*` and `Φ`

Both Global Neuronal Workspace accounts (Dehaene et al., 2011) and Integrated Information Theory (Tononi, 2004; Oizumi et al., 2014; Tononi & Koch, 2015) emphasize **recurrence**—the key property missing from single-forward-pass emergent workspaces in transformers (§2.4). To formalize this distinction cleanly, we modeled finite `n`-node discrete binary causal systems (`OrganismFormal/IIT.lean`) and defined `Φ(S)` as the exact Minimum Information Partition (MIP) over all proper directional bipartitions `A ↛ B`, measured by the scaled L1 effect-repertoire discrepancy under uniform noising of `A`.

Three machine-checked results follow:

- **Universal zero-`Φ` for feedforward systems (`feedforward_phi_zero`):** For *every* `n ≥ 2` and *every* strictly feedforward (topologically ordered) system, cutting the outgoing edges of a maximum-rank sink node induces zero discrepancy, forcing `Φ(S) = 0`. Consequently, **`Φ(S) > 0` mathematically requires causal recurrence** (`recurrent_necessary_for_phi_pos`).
- **Minimal recurrent witnesses:** A 2-node bidirectional feedback loop (`0 ↔ 1`) achieves `Φ = 4 > 0` (`recurrentCopyLoop2_phi_pos`), and a 3-node recurrent XOR ring achieves `Φ = 8 > 0` (`recurrentXorRing3_phi_pos`), whereas a 2-node feedforward copy system (`0 → 1`) has `Φ = 0`.
- **Formal separation of `Φ*` and `Φ` (`feedforward_maximal_coupling_zero_phi`):** In `Organism.Metrics`, we report a tractable coupling proxy `Φ* = I(focus; action)` rather than full IIT `Φ`. We proved both that `Φ*` collapses to zero when behavior degenerates to a constant action near death (`constant_action_independent`), and—crucially—that our 2-node feedforward copy system (`Φ = 0`) produces a bijective `(focus, action)` trace achieving **maximal binary mutual information (`Φ* = 1.0` bit)** when evaluated directly in Elixir (`Organism.IitCrosscheckTest`). This turns our methodological caveat into a formal theorem: high perception-to-action coupling (`Φ*`) is necessary for responsive control but does **not** certify genuine causal integration (`Φ > 0`).

---

## NEW REFERENCE ENTRIES (paste into §References, alphabetized)

de Moura, L., & Ullrich, S. (2021). The Lean 4 theorem prover and programming language. In A. Platzer & G. Sutcliffe (Eds.), *Automated Deduction – CADE 28* (pp. 625–635). Springer. https://doi.org/10.1007/978-3-030-79876-5_37

Oizumi, M., Albantakis, L., & Tononi, G. (2014). From the phenomenology to the mechanisms of consciousness: Integrated Information Theory 3.0. *PLOS Computational Biology*, 10(5), e1003588. https://doi.org/10.1371/journal.pcbi.1003588

*(Baars, 2002; Block, 1995; Dehaene et al., 2011; Tononi, 2004; Tononi & Koch, 2015; and Anthropic, 2026 are already cited in the manuscript and `j-space-descriptive-vs-prescriptive-gwt.md`.)*

---

## Merge & Replication Notes (not for the paper)

- **Recommended placement:** Insert §5.4 right after the empirical evaluation / `organism` ablation summary, and insert §6.5 immediately after §6.4 from `j-space-descriptive-vs-prescriptive-gwt.md`.
- **Update §7 Future Work #6:** With `ablated_noninterference` and `intact_broadcast_is_causal_cut` proved, item #6 ("A reportability probe") can be marked as formally characterized at the architectural level, with future work focused on extending the probe to natural-language self-reports in the LLM-backed `CognitiveAgent`.
- **Exact reproducibility commands for reviewers:**
  ```bash
  # 1. Verify all Lean 4 proofs (GWT + IIT, zero sorrys) and build the native oracle
  cd formal && lake build

  # 2. Run all 40 Elixir tests, including >1,000-tick differential verification & IIT checks
  cd ../organism && mix test
  ```
