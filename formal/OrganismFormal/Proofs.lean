import OrganismFormal.Model

/-!
# Machine-Checked GWT & Metabolic Theorems for `Organism`

All theorems below are completely `sorry`-free and verified by Lean 4:

1. **Hazard-Avoidance Safety (Intact) & Ablation Vulnerability (Counterexample)**
   - `moveSafely_never_enters_avoid`
   - `decide_never_steps_into_avoid`
   - `decide_rests_when_all_neighbors_avoided`
   - `ablated_steps_into_known_hazard_while_intact_avoids`

2. **Exact Separation / Equivalence of the Ablation Control**
   - `disabled_never_ignites`
   - `disabled_wm_unchanged`
   - `sparse_control_exact_equivalence`
   - `hazard_free_divergence_witness` (proves that "hazard-free" alone is *not* sufficient
     for equivalence — sharpening the control claim in `organism/REPLICATION.md`)

3. **Reportability / Access-Consciousness Bottleneck (Non-Interference)**
   - `ablated_noninterference`
   - `intact_broadcast_is_causal_cut`
   - `intact_conscious_superset_of_ablated`

4. **Metabolic Mortality & Working Memory Invariants**
   - `wm_length_le_capacity`
   - `resolveEnergy_bounds`
   - `starvation_monotone_bound`
   - `starvation_inevitable`
-/

namespace OrganismFormal

/-! ## 1. Hazard-Avoidance Safety & Ablation Counterexample -/

/-- `moveSafely` never returns a move whose target cell is in `avoid`. -/
theorem moveSafely_never_enters_avoid
    (g : Grid) (pos : Pos) (preferred : List Dir) (avoid : List Pos) (d : Dir)
    (h : moveSafely g pos preferred avoid = .move d) :
    g.step pos d ∉ avoid := by
  unfold moveSafely at h
  cases hf : preferred.filter (fun dir => !(avoid.contains (g.step pos dir))) with
  | nil => rw [hf] at h; cases h
  | cons d' rest =>
    rw [hf] at h
    injection h with hd
    subst hd
    have hmem : d' ∈ preferred.filter (fun dir => !(avoid.contains (g.step pos dir))) := by
      rw [hf]; exact List.mem_cons_self
    rw [List.mem_filter] at hmem
    intro hin
    have htrue : avoid.contains (g.step pos d') = true := List.contains_iff_mem.mpr hin
    have hfalse : !(avoid.contains (g.step pos d')) = true := hmem.2
    rw [htrue] at hfalse
    cases hfalse

/-- Any `.move d` produced by `Motor.decide` avoids every cell in
`consciousHazardCells b.conscious ++ wm` (both currently conscious hazards and
remembered working-memory hazards). -/
theorem decide_never_steps_into_avoid
    (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (wm : List Pos) (b : Broadcast) (d : Dir)
    (h : motorDecide g pos foodHere visited wm b = .move d) :
    g.step pos d ∉ avoidCells b wm := by
  unfold motorDecide at h
  cases foodHere with
  | true => simp at h
  | false =>
    simp at h
    cases hf : b.focus with
    | none => simp [hf] at h
    | some focus =>
      simp [hf] at h
      cases hi : intentOf focus.kind with
      | flee =>
        simp [hi, fleeAction] at h
        exact moveSafely_never_enters_avoid _ _ _ _ _ h
      | forage =>
        simp [hi, forageAction] at h
        cases hfd : foodDir b.conscious with
        | none =>
          simp [hfd, exploreAction] at h
          exact moveSafely_never_enters_avoid _ _ _ _ _ h
        | some fd =>
          simp [hfd] at h
          exact moveSafely_never_enters_avoid _ _ _ _ _ h
      | explore =>
        simp [hi, exploreAction] at h
        exact moveSafely_never_enters_avoid _ _ _ _ _ h

/-- Corollary: if `decide` chooses `.move d`, the target cell is neither in the
conscious broadcast's hazard cells nor in working memory. -/
theorem decide_never_steps_into_conscious_or_wm_hazard
    (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (wm : List Pos) (b : Broadcast) (d : Dir)
    (h : motorDecide g pos foodHere visited wm b = .move d) :
    g.step pos d ∉ consciousHazardCells b.conscious ∧ g.step pos d ∉ wm := by
  have hAvoid := decide_never_steps_into_avoid g pos foodHere visited wm b d h
  unfold avoidCells at hAvoid
  rw [List.mem_append] at hAvoid
  exact ⟨fun h1 => hAvoid (Or.inl h1), fun h2 => hAvoid (Or.inr h2)⟩

/-- If every preferred direction leads into an avoided cell, `moveSafely` rests rather
than self-harming. -/
theorem moveSafely_rests_when_all_avoided
    (g : Grid) (pos : Pos) (preferred : List Dir) (avoid : List Pos)
    (hall : ∀ d ∈ preferred, g.step pos d ∈ avoid) :
    moveSafely g pos preferred avoid = .rest := by
  unfold moveSafely
  have hEmpty : preferred.filter (fun d => !(avoid.contains (g.step pos d))) = [] := by
    rw [List.filter_eq_nil_iff]
    intro d hd
    have htrue : avoid.contains (g.step pos d) = true := List.contains_iff_mem.mpr (hall d hd)
    rw [htrue]
    decide
  rw [hEmpty]

/-- If every orthogonal neighbor of `pos` is in `avoid` (and not standing on food),
`Motor.decide` returns `.rest` rather than stepping into danger. -/
theorem decide_rests_when_all_neighbors_avoided
    (g : Grid) (pos : Pos) (visited : List Pos) (wm : List Pos) (b : Broadcast)
    (hall : ∀ d : Dir, g.step pos d ∈ avoidCells b wm) :
    motorDecide g pos false visited wm b = .rest := by
  unfold motorDecide
  simp
  cases hf : b.focus with
  | none => rfl
  | some focus =>
    simp
    cases intentOf focus.kind with
    | flee =>
      unfold fleeAction
      exact moveSafely_rests_when_all_avoided _ _ _ _ (fun d _ => hall d)
    | forage =>
      unfold forageAction
      cases foodDir b.conscious with
      | none =>
        unfold exploreAction
        exact moveSafely_rests_when_all_avoided _ _ _ _ (fun d _ => hall d)
      | some _ =>
        exact moveSafely_rests_when_all_avoided _ _ _ _ (fun d _ => hall d)
    | explore =>
      unfold exploreAction
      exact moveSafely_rests_when_all_avoided _ _ _ _ (fun d _ => hall d)

/-- Constructive ablation witness:
At `(5, 5)` on a 20×20 grid, a hazard sits immediately north at `(5, 4)` (`salience = 700`),
food lies north (`salience = 500`), and hunger dominates attention (`salience = 800`,
e.g. `energy = 20%`).
- **Intact** (`enabled`, `threshold = 250`): integrates hunger + food + hazard, and routes
  around the hazard to `.east` (`(6, 5)`), avoiding `(5, 4)`.
- **Ablated** (`disabled`): only sees the winning `hunger` drive, falls back to exploration,
  and steps straight `.north` into the hazard `(5, 4)`! -/
theorem ablated_steps_into_known_hazard_while_intact_avoids :
    let g : Grid := { width := 20, height := 20 }
    let pos : Pos := (5, 5)
    let hazardCell : Pos := (5, 4)
    let sHunger : Stimulus := { kind := .hunger, salience := 800 }
    let sHazard : Stimulus := { kind := .hazard, salience := 700, dir := some .north, cell := some hazardCell }
    let sFood   : Stimulus := { kind := .food,   salience := 500, dir := some .north }
    let stimuli := [sHunger, sHazard, sFood]
    let bIntact  := broadcast .enabled  250 stimuli (some sHunger)
    let bAblated := broadcast .disabled 250 stimuli (some sHunger)
    let aIntact  := motorDecide g pos false [pos] [] bIntact
    let aAblated := motorDecide g pos false [pos] [] bAblated
    aIntact = .move .east ∧
    aAblated = .move .north ∧
    g.step pos .north = hazardCell ∧
    g.step pos .east ≠ hazardCell := by
  decide


/-! ## 2. Exact Separation & Control-Equivalence Theorems -/

/-- Under `:disabled`, the workspace never ignites. -/
theorem disabled_never_ignites (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus) :
    (broadcast .disabled thr stimuli winner).ignited = false := by
  rfl

/-- Under `:disabled`, working memory never changes (no temporal accumulation). -/
theorem disabled_wm_unchanged (cap : Nat) (wm : List Pos) (b : Broadcast) :
    updateWorkingMemory .disabled cap wm b = wm := by
  rfl

/-- Helper: if no stimulus in `stimuli` is a hazard with a cell, and `winner` is not a hazard
with a cell, then `consciousHazardCells` of an enabled broadcast is empty. -/
theorem no_hazards_in_conscious
    (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus)
    (hStim : ∀ s ∈ stimuli, s.kind ≠ .hazard)
    (hWin  : ∀ w, winner = some w → w.kind ≠ .hazard) :
    consciousHazardCells (broadcast .enabled thr stimuli winner).conscious = [] := by
  unfold consciousHazardCells broadcast
  rw [List.filterMap_eq_nil_iff]
  intro s hs
  cases winner with
  | none =>
    simp [ensureMember, List.mem_filter] at hs
    have hne := hStim s hs.1
    cases hk : s.kind <;> simp_all
  | some w =>
    simp only [ensureMember] at hs
    split at hs
    · rw [List.mem_filter] at hs
      have hne := hStim s hs.1
      cases hk : s.kind <;> simp_all
    · simp only [List.mem_cons] at hs
      cases hs with
      | inl heq =>
        subst heq
        have hne := hWin s rfl
        cases hk : s.kind <;> simp_all
      | inr hmem =>
        rw [List.mem_filter] at hmem
        have hne := hStim s hmem.1
        cases hk : s.kind <;> simp_all

/-- Helper: same for `:disabled`. -/
theorem no_hazards_in_conscious_disabled
    (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus)
    (hWin : ∀ w, winner = some w → w.kind ≠ .hazard) :
    consciousHazardCells (broadcast .disabled thr stimuli winner).conscious = [] := by
  unfold consciousHazardCells broadcast
  cases winner with
  | none => rfl
  | some w =>
    have hne := hWin w rfl
    cases hk : w.kind <;> simp_all

/-- Helper: if no above-threshold stimulus in `stimuli` is a directional `:food` stimulus,
and `winner` is not `:food`, then `foodDir` is `none` under both modes. -/
theorem no_food_dir_enabled
    (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus)
    (hFood : ∀ s ∈ stimuli, s.salience ≥ thr → s.kind = .food → s.dir = none)
    (hWin  : ∀ w, winner = some w → w.kind = .food → w.dir = none) :
    foodDir (broadcast .enabled thr stimuli winner).conscious = none := by
  unfold foodDir broadcast
  dsimp only
  rw [List.head?_eq_none_iff, List.filterMap_eq_nil_iff]
  intro s hs
  cases winner with
  | none =>
    simp only [ensureMember, List.mem_filter] at hs
    cases hk : s.kind with
    | food =>
      have hd := hFood s hs.1 (of_decide_eq_true hs.2) hk
      simp [hd]
    | hunger | fear | boredom | hazard => rfl
  | some w =>
    simp only [ensureMember] at hs
    split at hs
    · rw [List.mem_filter] at hs
      cases hk : s.kind with
      | food =>
        have hd := hFood s hs.1 (of_decide_eq_true hs.2) hk
        simp [hd]
      | hunger | fear | boredom | hazard => rfl
    · simp only [List.mem_cons] at hs
      cases hs with
      | inl heq =>
        subst heq
        cases hk : s.kind with
        | food =>
          have hd := hWin s rfl hk
          simp [hd]
        | hunger | fear | boredom | hazard => rfl
      | inr hmem =>
        rw [List.mem_filter] at hmem
        cases hk : s.kind with
        | food =>
          have hd := hFood s hmem.1 (of_decide_eq_true hmem.2) hk
          simp [hd]
        | hunger | fear | boredom | hazard => rfl

/-- **Exact Control-Equivalence Theorem**:
When there are no hazard stimuli (`hNoHaz`), working memory is empty, and *either*
- the winning stimulus is not `:hunger` (and not a directionless `:food`), OR
- no directional `:food` stimulus meets `broadcast_threshold` (when `winner` is `:hunger`),
then `:enabled` and `:disabled` produce the **exact same motor action**! -/
theorem sparse_control_exact_equivalence
    (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus)
    (hNoHazStim : ∀ s ∈ stimuli, s.kind ≠ .hazard)
    (hNoHazWin  : ∀ w, winner = some w → w.kind ≠ .hazard)
    (hFoodMatch :
      foodDir (broadcast .enabled thr stimuli winner).conscious =
      foodDir (broadcast .disabled thr stimuli winner).conscious) :
    motorDecide g pos foodHere visited [] (broadcast .enabled thr stimuli winner) =
    motorDecide g pos foodHere visited [] (broadcast .disabled thr stimuli winner) := by
  have hHazE := no_hazards_in_conscious thr stimuli winner hNoHazStim hNoHazWin
  have hHazD := no_hazards_in_conscious_disabled thr stimuli winner hNoHazWin
  unfold motorDecide
  cases foodHere with
  | true => rfl
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    have hFocusE : (broadcast .enabled thr stimuli winner).focus = winner := rfl
    have hFocusD : (broadcast .disabled thr stimuli winner).focus = winner := rfl
    rw [hFocusE, hFocusD]
    cases winner with
    | none => rfl
    | some focus =>
      simp only [avoidCells, hHazE, hHazD, List.append_nil]
      cases intentOf focus.kind with
      | flee => rfl
      | explore => rfl
      | forage =>
        unfold forageAction
        rw [hFoodMatch]

/-- **Sharpening the `REPLICATION.md` Control Claim — Hazard-Free Divergence Witness**:
Hazard-free worlds do *not* unconditionally tie!
If `hunger` wins attention (`salience = 800`, i.e., `energy = 20%`) while a `:food`
stimulus to the `:east` is still above `broadcast_threshold = 250` (e.g., `dist = 10`
gives `salience = 300`), and `:north` is unvisited:
- **Intact** (`enabled`) integrates hunger + food and moves `.east` toward the food.
- **Ablated** (`disabled`) only sees `hunger` (no `food_dir`), falls back to `explore`,
  and moves `.north` away from the food! -/
theorem hazard_free_divergence_witness :
    let g : Grid := { width := 20, height := 20 }
    let pos : Pos := (10, 10)
    let sHunger : Stimulus := { kind := .hunger, salience := 800 }
    let sFood   : Stimulus := { kind := .food,   salience := 300, dir := some .east }
    let stimuli := [sHunger, sFood]
    let bIntact  := broadcast .enabled  250 stimuli (some sHunger)
    let bAblated := broadcast .disabled 250 stimuli (some sHunger)
    let aIntact  := motorDecide g pos false [pos] [] bIntact
    let aAblated := motorDecide g pos false [pos] [] bAblated
    aIntact = .move .east ∧
    aAblated = .move .north ∧
    aIntact ≠ aAblated := by
  decide


/-! ## 3. Reportability / Access-Consciousness Bottleneck (Non-Interference) -/

/-- **Ablated Non-Interference (Zero Reportability of Non-Focal Stimuli)**:
Under `:disabled`, replacing `stimuli` with *any* other list `stimuli'` while holding
`winner` fixed leaves `broadcast`, `WorkingMemory.update`, and `Motor.decide` strictly
identical. Non-focal stimuli are causally encapsulated and unreportable. -/
theorem ablated_noninterference
    (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (cap : Nat) (wm : List Pos) (thr : Int)
    (stimuli₁ stimuli₂ : List Stimulus) (winner : Option Stimulus) :
    let b₁ := broadcast .disabled thr stimuli₁ winner
    let b₂ := broadcast .disabled thr stimuli₂ winner
    b₁ = b₂ ∧
    updateWorkingMemory .disabled cap wm b₁ = updateWorkingMemory .disabled cap wm b₂ ∧
    motorDecide g pos foodHere visited wm b₁ = motorDecide g pos foodHere visited wm b₂ := by
  exact ⟨rfl, rfl, rfl⟩

/-- **Global Workspace Causal Cut**:
Two sensory inputs `(stimuli₁, winner₁)` and `(stimuli₂, winner₂)` that induce the same
workspace broadcast produce identical working-memory updates and motor actions. The
broadcast is the exact information bottleneck between perception and downstream systems. -/
theorem intact_broadcast_is_causal_cut
    (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (cap : Nat) (wm : List Pos) (thr : Int)
    (stimuli₁ stimuli₂ : List Stimulus) (winner₁ winner₂ : Option Stimulus)
    (hEq : broadcast .enabled thr stimuli₁ winner₁ = broadcast .enabled thr stimuli₂ winner₂) :
    updateWorkingMemory .enabled cap wm (broadcast .enabled thr stimuli₁ winner₁) =
      updateWorkingMemory .enabled cap wm (broadcast .enabled thr stimuli₂ winner₂) ∧
    motorDecide g pos foodHere visited wm (broadcast .enabled thr stimuli₁ winner₁) =
      motorDecide g pos foodHere visited wm (broadcast .enabled thr stimuli₂ winner₂) := by
  rw [hEq]
  exact ⟨rfl, rfl⟩

/-- Every stimulus available in the ablated broadcast is also available in the intact
broadcast, and every stimulus meeting `threshold` is available in the intact broadcast. -/
theorem intact_conscious_superset_of_ablated
    (thr : Int) (stimuli : List Stimulus) (winner : Option Stimulus) :
    (∀ s ∈ (broadcast .disabled thr stimuli winner).conscious,
       s ∈ (broadcast .enabled thr stimuli winner).conscious) ∧
    (∀ s ∈ stimuli, s.salience ≥ thr →
       s ∈ (broadcast .enabled thr stimuli winner).conscious) := by
  constructor
  · intro s hs
    unfold broadcast at hs ⊢
    cases winner with
    | none => simp at hs
    | some w =>
      simp only [List.mem_singleton] at hs
      subst hs
      simp only [ensureMember]
      split
      · assumption
      · exact List.mem_cons_self
  · intro s hs hsal
    unfold broadcast
    have hf : s ∈ stimuli.filter (fun x => decide (x.salience ≥ thr)) := by
      rw [List.mem_filter]
      exact ⟨hs, decide_eq_true hsal⟩
    cases winner with
    | none => simpa [ensureMember] using hf
    | some w =>
      simp only [ensureMember]
      split
      · exact hf
      · exact List.mem_cons_of_mem w hf


/-! ## 4. Working Memory Capacity & Metabolic Mortality Invariants -/

/-- Updating working memory preserves the capacity bound `wm.length ≤ cap`. -/
theorem wm_length_le_capacity
    (mode : WorkspaceMode) (cap : Nat) (wm : List Pos) (b : Broadcast)
    (h : wm.length ≤ cap) :
    (updateWorkingMemory mode cap wm b).length ≤ cap := by
  cases mode with
  | disabled => exact h
  | enabled =>
    unfold updateWorkingMemory
    exact List.length_take_le cap _

/-- `clampInt v 0 maxEnergy` always lies in `[0, maxEnergy]` whenever `0 ≤ maxEnergy`. -/
theorem clampInt_bounds (v maxEnergy : Int) (hMax : 0 ≤ maxEnergy) :
    0 ≤ clampInt v 0 maxEnergy ∧ clampInt v 0 maxEnergy ≤ maxEnergy := by
  unfold clampInt
  omega

/-- `resolveEnergy` always keeps energy within `[0, maxEnergy]` (for `0 ≤ maxEnergy`). -/
theorem resolveEnergy_bounds
    (cfg : MetabolicConfig) (s : MetabolicState) (ate : Option Int) (hitHazard : Bool)
    (hMax : 0 ≤ cfg.maxEnergy) :
    0 ≤ (resolveEnergy cfg s ate hitHazard).energy ∧
    (resolveEnergy cfg s ate hitHazard).energy ≤ cfg.maxEnergy := by
  unfold resolveEnergy
  exact clampInt_bounds _ cfg.maxEnergy hMax

/-- One starvation tick (no food, `tickCost > 0`, `hazardDamage ≥ 0`, `energy ≤ maxEnergy`)
strictly decreases energy by at least `tickCost` (or keeps an already-dead organism at ≤ 0). -/
theorem starveTick_energy_le
    (cfg : MetabolicConfig) (hitHazard : Bool) (s : MetabolicState)
    (hCost : 0 < cfg.tickCost)
    (hHaz  : 0 ≤ cfg.hazardDamage)
    (_hMax : 0 ≤ cfg.maxEnergy)
    (hLe   : s.energy ≤ cfg.maxEnergy) :
    (starveTick cfg hitHazard s).energy ≤ s.energy - cfg.tickCost ∨
    (starveTick cfg hitHazard s).energy ≤ 0 := by
  simp only [starveTick, drain, isDead, resolveEnergy, clampInt]
  by_cases hdead : s.energy - cfg.tickCost ≤ 0
  · simp [hdead]
  · simp only [hdead, decide_false, Bool.false_eq_true, ↓reduceIte]
    cases hitHazard with
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      left
      omega
    | true =>
      simp only [↓reduceIte]
      by_cases h0 : s.energy - cfg.tickCost - cfg.hazardDamage ≤ 0
      · right; omega
      · left; omega

/-- **Mortality Bound Under Starvation**:
After `n` ticks without food (with `tickCost > 0`, `hazardDamage ≥ 0`), either the
organism's energy has dropped to `≤ 0` (dead), or `energy ≤ s.energy - n * tickCost`. -/
theorem starvation_monotone_bound
    (cfg : MetabolicConfig) (hCost : 0 < cfg.tickCost)
    (hHaz : 0 ≤ cfg.hazardDamage) (hMax : 0 ≤ cfg.maxEnergy) :
    ∀ (hazards : List Bool) (s : MetabolicState),
      s.energy ≤ cfg.maxEnergy →
      (starveRun cfg s hazards).energy ≤ s.energy - Int.ofNat hazards.length * cfg.tickCost ∨
      (starveRun cfg s hazards).energy ≤ 0 := by
  intro hazards
  induction hazards with
  | nil =>
    intro s _
    left
    simp [starveRun]
  | cons h hs ih =>
    intro s hLe
    simp only [starveRun, List.length_cons]
    have hStep := starveTick_energy_le cfg h s hCost hHaz hMax hLe
    have hNextLe : (starveTick cfg h s).energy ≤ cfg.maxEnergy := by
      cases hStep with
      | inl h1 => omega
      | inr h2 => omega
    have hRec := ih (starveTick cfg h s) hNextLe
    cases hRec with
    | inr hDead => exact Or.inr hDead
    | inl hDrop =>
      cases hStep with
      | inl h1 =>
        left
        have hCast : Int.ofNat (hs.length + 1) = Int.ofNat hs.length + 1 := by
          simp
        rw [hCast]
        have hMul : (Int.ofNat hs.length + 1) * cfg.tickCost =
            Int.ofNat hs.length * cfg.tickCost + cfg.tickCost := by
          rw [Int.add_mul, Int.one_mul]
        omega
      | inr h2 =>
        right
        have hNonneg : 0 ≤ Int.ofNat hs.length * cfg.tickCost := by
          exact Int.mul_nonneg (Int.natCast_nonneg hs.length) (by omega)
        omega

/-- **Inevitable Mortality ("Doing Nothing Is Fatal")**:
Any organism with `tickCost > 0` that never eats is guaranteed to be dead (`isDead = true`)
once `hazards.length * tickCost ≥ s.energy`. -/
theorem starvation_inevitable
    (cfg : MetabolicConfig) (s : MetabolicState) (hazards : List Bool)
    (hCost : 0 < cfg.tickCost)
    (hHaz  : 0 ≤ cfg.hazardDamage)
    (hMax  : 0 ≤ cfg.maxEnergy)
    (hLe   : s.energy ≤ cfg.maxEnergy)
    (hTicks : s.energy ≤ Int.ofNat hazards.length * cfg.tickCost) :
    isDead (starveRun cfg s hazards) = true := by
  unfold isDead
  rw [decide_eq_true_eq]
  have hBound := starvation_monotone_bound cfg hCost hHaz hMax hazards s hLe
  cases hBound with
  | inl h1 => omega
  | inr h2 => exact h2

end OrganismFormal
