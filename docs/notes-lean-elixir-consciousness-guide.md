# Easy Study Notes: Understanding Our Lean 4 + Elixir Consciousness Proofs

A plain-English guide to everything we built and proved in `formal/` and `organism/` — no formal-methods background required.

---

## 1. The Big Idea in One Sentence

- **Elixir is the wind tunnel:** you run 100 simulated worlds and *observe* that organisms with a Global Workspace live longer.
- **Lean 4 is the laws of aerodynamics:** you *prove* mathematically what **must** be true in *every possible* world — even ones your 100 seeds never generated.

And by connecting them with a **cross-check test**, Elixir runs real simulations and asks the compiled Lean program (`organism-oracle`) on every single tick: *"Do we agree 100% on what the organism should feel, remember, and do?"*

---

## 2. How the Two Codebases Map to Each Other

| Elixir (`organism/lib/organism/`) | Lean 4 (`formal/OrganismFormal/`) | What it represents |
| :--- | :--- | :--- |
| `World.step/3` | `Grid.step` (`Model.lean`) | Moving north/south/east/west inside the 20×20 grid |
| `Workspace.broadcast/3` | `broadcast` (`Model.lean`) | The `:enabled` vs `:disabled` "consciousness switch" |
| `WorkingMemory.update/2` | `updateWorkingMemory` (`Model.lean`) | The 7-slot short-term hazard memory |
| `Motor.decide/3` | `motorDecide` (`Model.lean`) | Picking `:eat`, `:rest`, or `{:move, dir}` |
| `Metabolism` | `drain`, `resolveEnergy`, `starveRun` (`Model.lean`) | Energy drain, damage, and death (`energy ≤ 0`) |
| `Metrics.integration/1` (`Φ*`) | `EmpiricallyIndependent` + `phi` (`IIT.lean`) | Comparing our `Φ*` proxy against real IIT `Φ` |

> **Why integers in Lean instead of floats?**  
> Computers represent decimal floats like `0.25` or `0.6 - 11 * 0.03` with tiny binary rounding quirks. In Lean we scale numbers into exact whole integers (e.g., `0.25 → 250`, `1.0 → 1000`), so proofs are clean, exact, and universal.

---

## 3. Part A — The GWT Proofs (`Proofs.lean`), Explained Simply

### Proof 1: Why the Intact Organism Avoids Danger (and the Ablated One Walks Into It)

```
   Intact (:enabled)                         Ablated (:disabled)
   ───────────────────                       ───────────────────
   [hunger=800, hazard=700, food=500]        [hunger=800, hazard=700, food=500]
             │                                         │
             ▼  Attention picks winner: hunger         ▼  Attention picks winner: hunger
             │                                         │
             ▼  Workspace broadcasts ALL ≥ 250         ▼  No workspace! Drops everything else
   conscious = [hunger, hazard, food]        conscious = [hunger]
             │                                         │
             ▼  Motor sees food (N) + hazard (N)       ▼  Motor sees ONLY hunger (blind!)
     Routes EAST safely!                       Explores NORTH → walks into hazard!
```

- **What Lean proved universally (`decide_never_steps_into_avoid`):**  
  Whenever a hazard is in `conscious` or `working_memory`, `motorDecide` will **never** step onto it — across *every possible* grid size, position, and stimulus combination. If all 4 directions are hazards, it chooses `:rest` instead of self-harm (`decide_rests_when_all_neighbors_avoided`).
- **What Lean proved by counterexample (`ablated_steps_into_known_hazard_while_intact_avoids`):**  
  At `(5, 5)` with a hazard north at `(5, 4)` and low energy (`20%`), hunger beats hazard in attention (`0.8 > 0.7`). Intact routes `:east`; ablated walks `:north` right into `(5, 4)`.
- **How the proof works in 2 lines:**  
  `moveSafely` filters out every direction whose target cell is in `avoid` before picking the first remaining direction. So any direction it returns *had* to pass `!(avoid.contains target)`.

---

### Proof 2: The Surprise Discovery About Our `sparse` Control!

In `organism/REPLICATION.md`, the hazard-free `sparse` world was a **100/100 tie** between intact and ablated. It is very tempting to conclude: *"No hazards ⇒ intact and ablated always behave identically."*

**Lean caught a hidden flaw in that assumption!**

When we tried to prove "no hazards ⇒ identical actions", Lean forced us to look at the `forage` branch:
- What if there are **zero hazards**, the organism is very hungry (`energy = 20%`, so `hunger = 0.8` beats `food = 0.33`), AND food is 9 cells to the `:east` (`0.33 ≥ 0.25` threshold)?
  - **Intact** broadcasts `[hunger, food(east)]` → moves **`:east`** toward food!
  - **Ablated** only gets `[hunger]` → doesn't know where food is → falls back to `explore` → moves **`:north`** away from food!

Lean proved **both sides** of this coin:
1. `sparse_control_exact_equivalence`: Intact and ablated *do* match whenever there are no hazards, empty memory, **and** `foodDir` agrees in both modes (e.g., food already won attention, or food is too far away to cross `broadcast_threshold`).
2. `hazard_free_divergence_witness`: A concrete 0-hazard state where they **diverge** — and we verified it happens in real Elixir too (`Organism.FormalCrosscheckTest`)!

**Takeaway for your article:** A Global Workspace helps whenever *any* two specialists must combine information — not just *hunger + danger*, but also *internal hunger + external food location*.

---

### Proof 3: Reportability & Access Consciousness (Non-Interference)

Anthropic's 2026 J-space paper asked: *what makes an internal representation "consciously accessible" / reportable?*

Lean proves the exact structural boundary in two tiny, crystal-clear theorems:
- **`ablated_noninterference`:** Under `:disabled`, you can swap out all the non-winning stimuli for *anything you want* — hazards, food, fear, anything — and working memory + motor action are **100% identical**. Those stimuli are completely invisible downstream (zero reportability).
- **`intact_broadcast_is_causal_cut`:** Under `:enabled`, if two totally different sensory worlds produce the same `broadcast`, then memory and action are **100% identical**. Everything perception does to behavior *must* pass through the workspace bottleneck.

---

### Proof 4: Working Memory Cap & "Doing Nothing Is Fatal"

- **`wm_length_le_capacity`:** Working memory never grows past its limit (`7` by default), because `updateWorkingMemory` ends with `.take capacity`.
- **`resolveEnergy_bounds`:** Energy is always clamped in `[0, max_energy]`.
- **`starvation_inevitable`:** If `tick_cost > 0` and the organism never eats, every tick drops energy by at least `tick_cost`. By induction over the number of ticks, once `ticks * tick_cost ≥ initial_energy`, `isDead` **must** be `true`.

---

## 4. Part B — The IIT Proofs (`IIT.lean`), Explained Simply

### What Is IIT's `Φ` (Phi) Without the Scary Math?

Imagine a tiny machine made of switches (`true`/`false`) that update each tick based on other switches.

To test if the machine is a **unified whole** or just **separable parts**, Tononi's IIT asks:
> *"Can I slice the machine into two non-empty groups `A` and `B`, cut all wires going from `A → B` (replacing them with random static), and see **zero difference** in how `B` behaves?"*

- If **YES** (there exists at least one painless cut) → **`Φ = 0`**. The system isn't truly integrated as one whole.
- If **NO** (every possible cut breaks *some* live signal) → **`Φ > 0`**, equal to the damage caused by the *least painful* cut (the **Minimum Information Partition**, or MIP).

```
   Feedforward (Φ = 0)                Recurrent Loop (Φ = 4 > 0)
   ───────────────────                ──────────────────────────
     [ 0 ] ─────▶ [ 1 ]                  [ 0 ] ─────▶ [ 1 ]
                                           ▲            │
   Cut A={1} ↛ B={0}:                      └────────────┘
   No wires go from 1 to 0!           Cut {0}↛{1}? Breaks 0→1 (damage = 4)
   Damage = 0  ⇒  Φ = 0               Cut {1}↛{0}? Breaks 1→0 (damage = 4)
                                      Every cut hurts  ⇒  Φ = 4 > 0
```

### The Four IIT Theorems We Proved

1. **Universal Feedforward Theorem (`feedforward_phi_zero`)**  
   *Works for ANY number of nodes `n ≥ 2` (2, 10, 1,000,000 — any finite size!).*  
   **How the proof works in 3 lines:**
   1. A feedforward network has no cycles, so every node can be given a layer number (`rank`) where wires only go from smaller `rank` to larger `rank`.
   2. Pick the node `s` at the very last layer (highest `rank`).
   3. Because nothing has a higher `rank` than `s`, **zero wires leave `s`**. So cutting `A = {s} ↛ B = everyone else` causes **zero damage** (`cutDiscrepancy = 0`). Therefore `Φ = 0`!

2. **Recurrence Is Necessary (`recurrent_necessary_for_phi_pos`)**  
   Just the flip side of Theorem 1: if a system has `Φ > 0`, it **cannot** be feedforward — it *must* have a feedback loop (recurrence). This directly connects to your article's contrast between single-pass transformers (J-space) and recurrent workspaces!

3. **Minimal Recurrent Loops Actually Have `Φ > 0`**  
   - `feedforwardCopy2` (`0 → 1`): **`Φ = 0`**
   - `recurrentCopyLoop2` (`0 ↔ 1`): **`Φ = 4 > 0`**
   - `recurrentXorRing3` (`0 → 1 → 2 → 0` with XOR): **`Φ = 8 > 0`**

4. **Why Our `Φ*` Metric ≠ Real IIT `Φ` (`feedforward_maximal_coupling_zero_phi`)**  
   In `organism/lib/organism/metrics.ex`, `Φ*` measures mutual information `I(focus; action)` — basically *"if I know what you focused on, how well can I predict what you did?"*
   - **Good property (`constant_action_independent`):** Near death, if the organism gets stuck repeating one action (`:rest, :rest, :rest...`), focus and action become statistically independent, so `Φ* = 0.0`.
   - **Why `Φ*` is NOT `Φ`:** Look at `feedforwardCopy2` (`0 → 1`), where `node 1` simply copies `node 0`:
     - When `focus = false`, `action = false`.
     - When `focus = true`, `action = true`.
     - Knowing `focus` predicts `action` with **100% certainty** → Elixir computes **`Φ* = 1.0` bit** (the highest possible score for 2 symbols!).
     - Yet Lean proves **`Φ = 0`**, because there is zero feedback from `1` back to `0`!

   So a dumb lookup table can score **maximum `Φ*`** while having **zero IIT `Φ`**. That makes your honesty disclaimer in `metrics.ex` a machine-checked mathematical theorem.

---

## 5. Mini-Glossary: Reading the Lean 4 Files If You Know Elixir

| Lean 4 syntax | Closest Elixir mental model | What it means |
| :--- | :--- | :--- |
| `inductive Dir \| north \| south ...` | `@type dir :: :north \| :south \| ...` | A closed set of tagged variants (sum type) |
| `structure Broadcast where ...` | `defstruct [:focus, :conscious, :ignited]` | A typed struct |
| `def f (x : Int) : Int := ...` | `def f(x), do: ...` | A pure function (guaranteed to terminate!) |
| `Fin n` | Integer in `0..(n - 1)` with a proof it's in bounds | Node index that can never go out of bounds |
| `theorem name (...) : Claim := by ...` | A test that runs on **all infinitely many inputs at once** | Lean refuses to compile if even 1 step has a gap |
| `decide` / `decide +kernel` | Running an exact computation and checking `true` | Used for concrete witnesses (like `Φ = 4`) |
| `omega` | Automatic linear integer arithmetic solver | Proves inequalities like `a ≤ b` and `0 ≤ clamp v 0 m` |
| `cases x with \| ...` | `case x do ... end` | Splits a proof into one sub-proof per variant |
| `induction xs with \| nil \| cons` | Structural recursion over a list | Proves a claim for lists of *any* length |
| `rw [h]` | Substituting `A` for `B` when `h : A = B` | Rewrites the goal using an equation |

---

## 6. Try Exploring It Yourself

```bash
# 1. Re-verify every Lean 4 proof (GWT + IIT) and rebuild the oracle
cd formal && lake build

# 2. Ask the compiled Lean oracle for the exact IIT Φ values directly
./.lake/build/bin/organism-oracle --iit
# Output:
# feedforwardCopy2	0
# recurrentCopyLoop2	4
# recurrentXorRing3	8

# 3. Run all 40 Elixir tests (including >1,000-tick differential verification & IIT checks)
cd ../organism && mix test
```

**Fun experiment to try:**  
Open `formal/OrganismFormal/Proofs.lean`, change `aIntact = .move .east` to `aIntact = .move .west` in `ablated_steps_into_known_hazard_while_intact_avoids`, and run `lake build`. Lean immediately rejects the file! Now you've seen firsthand why a green `lake build` means a machine-checked guarantee.
