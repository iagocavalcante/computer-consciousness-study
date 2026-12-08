# Formal — Lean 4 Verification of `Organism` (GWT Core)

Machine-checked Lean 4 proofs over an exact-arithmetic mirror of the core
Global Workspace Theory (GWT) and metabolic rules in [`../organism/`](../organism/),
plus a compiled native oracle (`organism-oracle`) cross-checked tick-by-tick
against Elixir's `ExUnit` test suite.

## Structure

- [`OrganismFormal/Model.lean`](OrganismFormal/Model.lean) — Exact integer model of
  `World.step`, `Workspace.broadcast`, `WorkingMemory.update`, `Motor.decide`, and
  `Metabolism` (`drain`, `resolveEnergy`, `isDead`, `starveRun`).
- [`OrganismFormal/Proofs.lean`](OrganismFormal/Proofs.lean) — `sorry`-free proofs across
  four theorem families:
  1. **Hazard-Avoidance Safety & Ablation Counterexample**
     - `decide_never_steps_into_avoid` / `decide_never_steps_into_conscious_or_wm_hazard`:
       any `.move d` avoids every conscious hazard and every hazard in working memory.
     - `decide_rests_when_all_neighbors_avoided`: rests rather than self-harming when surrounded.
     - `ablated_steps_into_known_hazard_while_intact_avoids`: constructive witness where
       `:enabled` routes safely east around `(5, 4)` while `:disabled` walks straight into it.
  2. **Exact Ablation Control Boundary**
     - `disabled_never_ignites` & `disabled_wm_unchanged`.
     - `sparse_control_exact_equivalence`: exact sufficient conditions for `:enabled` and
       `:disabled` to produce identical actions.
     - `hazard_free_divergence_witness`: proves that **hazard-free alone is not sufficient**
       for a tie — if `hunger` beats `food` while `food` is still above `broadcast_threshold`,
       intact forages toward food while ablated blindly explores away.
  3. **Reportability / Access-Consciousness Bottleneck (Non-Interference)**
     - `ablated_noninterference`: non-focal stimuli have zero causal effect under `:disabled`.
     - `intact_broadcast_is_causal_cut`: `broadcast` is the exact causal bottleneck between
       perception and downstream motor/memory systems.
     - `intact_conscious_superset_of_ablated`.
  4. **Working Memory & Metabolic Mortality Invariants**
     - `wm_length_le_capacity`, `resolveEnergy_bounds`.
     - `starvation_monotone_bound` & `starvation_inevitable` ("doing nothing is fatal").
- [`OrganismFormal/IIT.lean`](OrganismFormal/IIT.lean) — Machine-checked Integrated
  Information Theory (IIT) & `Φ*` separation proofs:
  1. **Universal Feedforward Theorem (`feedforward_phi_zero`)**: for *any* `n ≥ 2` and
     *any* topologically ordered (acyclic) `n`-node binary causal system, `Φ(S) = 0`.
  2. **Recurrence Necessity (`recurrent_necessary_for_phi_pos`)**: `Φ(S) > 0` implies
     no feedforward ordering exists (causal feedback is necessary).
  3. **Minimal Recurrent Witnesses**: `recurrentCopyLoop2` (`Φ = 4 > 0`) and
     `recurrentXorRing3` (`Φ = 8 > 0`), vs. `feedforwardCopy2` (`Φ = 0`).
  4. **`Φ*` vs IIT `Φ` Separation & Death Collapse**:
     - `constant_action_independent`: collapsing to a constant action forces empirical
       independence (`I(focus; action) = 0`).
     - `feedforward_maximal_coupling_zero_phi`: `feedforwardCopy2` has `Φ = 0` yet
       maximal deterministic input→action coupling (`Φ* = 1.0` bit in `Organism.Metrics`).
- [`Main.lean`](Main.lean) — Native CLI (`organism-oracle`, plus `--iit` mode) used by
  [`../organism/test/organism/formal_crosscheck_test.exs`](../organism/test/organism/formal_crosscheck_test.exs)
  and [`../organism/test/organism/iit_crosscheck_test.exs`](../organism/test/organism/iit_crosscheck_test.exs)
  to cross-check Elixir runs and `Organism.Metrics` against the Lean model.

## Run

```bash
# 1. Type-check all Lean 4 proofs and compile `organism-oracle`
cd formal
lake build

# 2. Cross-check Elixir against the Lean oracle (plus all existing organism tests)
cd ../organism
mix test
```
