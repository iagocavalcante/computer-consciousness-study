/-!
# Integrated Information Theory (IIT) & `Φ*` Separation Proofs

Formalizes finite discrete causal systems and the Minimum Information Partition (MIP)
from Integrated Information Theory (Tononi 2004; Oizumi, Albantakis & Tononi 2014),
and proves the core claims from `../07-integrated-information-theory/README.md` and
`../organism/lib/organism/metrics.ex`:

1. **Universal Feedforward Theorem (`feedforward_phi_zero`)**:
   For *any* `n ≥ 2` and *any* strictly feedforward (acyclic / topologically ordered)
   `n`-node binary causal system `S`, `Φ(S) = 0`.
2. **Recurrence Necessity (`recurrent_necessary_for_phi_pos`)**:
   If `Φ(S) > 0`, then `S` admits no feedforward topological ordering (causal feedback /
   recurrence is mathematically necessary for positive integrated information).
3. **Constructive Recurrent Witnesses (`recurrent_copy_loop_phi_pos`, `recurrent_ring3_phi_pos`)**:
   A 2-node bidirectional feedback loop has `Φ = 4 > 0`, and a 3-node recurrent ring
   has `Φ > 0`.
4. **`Φ*` vs IIT `Φ` Separation (`feedforward_maximal_coupling_zero_phi`)** &
   **Death-Collapse Independence (`constant_action_independent`)**:
   - Proves that when an organism's action stream collapses to a constant action (as
     near death in `Organism.Metrics`), focus and action are statistically independent
     (`count(f, a) * N = count(f) * count(a)`), forcing `I(focus; action) = 0`.
   - Exhibits a strictly feedforward system (`feedforwardCopy2`) with **`Φ = 0`** whose
     input→output trajectory has **maximal deterministic coupling** (`Φ* = 1.0` bit in
     `Organism.Metrics`), formally proving why the `Φ*` proxy is strictly weaker than IIT `Φ`.
-/

namespace OrganismFormal.IIT

/-- State of an `n`-node binary causal system. -/
abbrev State (n : Nat) := Fin n → Bool

/-- A finite `n`-node binary discrete causal system specified by its transition function. -/
structure CausalSystem (n : Nat) where
  step : State n → State n

/-- Flip coordinate `i` of a binary state. -/
def flipBit {n : Nat} (x : State n) (i : Fin n) : State n :=
  fun k => if k = i then !x k else x k

/-- Node `j` effectively depends on node `i` if flipping `i` can change `j`'s next state. -/
def EffectiveEdge {n : Nat} (S : CausalSystem n) (i j : Fin n) : Prop :=
  ∃ x : State n, S.step (flipBit x i) j ≠ S.step x j

/-- Enumerate all `2^n` binary states of length `n` as a finite list. -/
def allStates : (n : Nat) → List (State n)
  | 0 => [fun i => Fin.elim0 i]
  | n + 1 =>
    let prev := allStates n
    let withBit (b : Bool) (s : State n) : State (n + 1) :=
      fun i => Fin.cases b s i
    prev.map (withBit false) ++ prev.map (withBit true)

/-- Every binary state appears in `allStates n`. -/
theorem mem_allStates : ∀ {n : Nat} (s : State n), s ∈ allStates n
  | 0, s => by
    simp only [allStates, List.mem_singleton]
    funext i
    exact Fin.elim0 i
  | n + 1, s => by
    simp only [allStates, List.mem_append, List.mem_map]
    let tail : State n := fun k => s k.succ
    have htail : tail ∈ allStates n := mem_allStates tail
    cases h0 : s 0 with
    | false =>
      left
      refine ⟨tail, htail, ?_⟩
      funext i
      cases i using Fin.cases with
      | zero => simp [h0]
      | succ k => simp [tail]
    | true =>
      right
      refine ⟨tail, htail, ?_⟩
      funext i
      cases i using Fin.cases with
      | zero => simp [h0]
      | succ k => simp [tail]

/-- Two states agree on all nodes outside `A` (i.e., on `B = ¬A`). -/
def agreesOutside {n : Nat} (A : State n) (x x' : State n) : Bool :=
  (List.finRange n).all fun k => if A k then true else x' k == x k

/-- Exact scaled L1 effect-discrepancy of cutting directed edges `A ↛ B` (`B = ¬A`).
For each state `x`, each alternative state `x'` agreeing with `x` on `B` (uniformly
noising `A`), and each node `j ∈ B`, counts whether `S.step x' j ≠ S.step x j`.
This equals `2^|A| · ∑_x ∑_{j ∈ B} (1/2) · ‖P(Y_j | x) - P_{cut(A↛B)}(Y_j | x)‖₁`. -/
def cutDiscrepancy {n : Nat} (S : CausalSystem n) (A : State n) : Nat :=
  let states := allStates n
  let nodes := List.finRange n
  states.foldl (fun acc x =>
    states.foldl (fun acc2 x' =>
      if agreesOutside A x x' then
        nodes.foldl (fun acc3 j =>
          if !A j && (S.step x' j != S.step x j) then acc3 + 1 else acc3
        ) acc2
      else acc2
    ) acc
  ) 0

/-- A directional bipartition `A` is proper if both `A` and `B = ¬A` are non-empty. -/
def isProperCut {n : Nat} (A : State n) : Bool :=
  (List.finRange n).any (fun i => A i) && (List.finRange n).any (fun i => !A i)

/-- All proper directional cuts of an `n`-node system. -/
def properCuts (n : Nat) : List (State n) :=
  (allStates n).filter isProperCut

/-- Minimum of a list of natural numbers (0 on empty list). -/
def minList : List Nat → Nat
  | [] => 0
  | x :: xs => xs.foldl min x

/-- **Integrated Information `Φ(S)`** (exact scaled Minimum Information Partition):
the minimum `cutDiscrepancy` over all proper directional cuts `A ↛ B`. -/
def phi {n : Nat} (S : CausalSystem n) : Nat :=
  minList ((properCuts n).map (cutDiscrepancy S))

/-! ## Helper Lemmas on `foldl`, `minList`, and State Replacement -/

theorem foldl_min_le_init (xs : List Nat) (init : Nat) :
    xs.foldl min init ≤ init := by
  induction xs generalizing init with
  | nil => exact Nat.le_refl init
  | cons y ys ih =>
    simp only [List.foldl_cons]
    exact Nat.le_trans (ih (min init y)) (Nat.min_le_left init y)

theorem foldl_min_le_mem (xs : List Nat) (init : Nat) (v : Nat) (hv : v ∈ xs) :
    xs.foldl min init ≤ v := by
  induction xs generalizing init with
  | nil => cases hv
  | cons y ys ih =>
    simp only [List.foldl_cons]
    simp only [List.mem_cons] at hv
    cases hv with
    | inl heq =>
      subst heq
      exact Nat.le_trans (foldl_min_le_init ys (min init v)) (Nat.min_le_right init v)
    | inr hmem =>
      exact ih (min init y) hmem

theorem minList_le_of_mem {xs : List Nat} {v : Nat} (hv : v ∈ xs) :
    minList xs ≤ v := by
  cases xs with
  | nil => cases hv
  | cons y ys =>
    simp only [minList]
    simp only [List.mem_cons] at hv
    cases hv with
    | inl heq =>
      subst heq
      exact foldl_min_le_init ys v
    | inr hmem =>
      exact foldl_min_le_mem ys y v hmem

theorem foldl_add_zero {α : Type} (xs : List α) (f : α → Nat)
    (hzero : ∀ a ∈ xs, f a = 0) :
    xs.foldl (fun acc a => acc + f a) 0 = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.foldl_cons]
    have hx : f x = 0 := hzero x List.mem_cons_self
    rw [hx, Nat.add_zero]
    exact ih (fun a ha => hzero a (List.mem_cons_of_mem x ha))

theorem foldl_zero_of_step {α : Type} (xs : List α) (step : Nat → α → Nat)
    (h : ∀ a ∈ xs, step 0 a = 0) :
    xs.foldl step 0 = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.foldl_cons]
    rw [h x List.mem_cons_self]
    exact ih (fun a ha => h a (List.mem_cons_of_mem x ha))

/-- Key lemma: if `S.step x' j = S.step x j` whenever `x'` agrees with `x` outside `A`
and `A j = false`, then `cutDiscrepancy S A = 0`. -/
theorem cutDiscrepancy_eq_zero_of_no_cross_effect {n : Nat} (S : CausalSystem n) (A : State n)
    (hNoEffect : ∀ x x' : State n, agreesOutside A x x' = true →
      ∀ j : Fin n, A j = false → S.step x' j = S.step x j) :
    cutDiscrepancy S A = 0 := by
  unfold cutDiscrepancy
  apply foldl_zero_of_step
  intro x _
  apply foldl_zero_of_step
  intro x' _
  split
  · rename_i hAgree
    apply foldl_zero_of_step
    intro j _
    by_cases hAj : A j = false
    · have heq := hNoEffect x x' hAgree j hAj
      simp [hAj, heq]
    · have hAjT : A j = true := by cases h : A j <;> simp_all
      simp [hAjT]
  · rfl

/-- If `A` is a proper cut and `cutDiscrepancy S A = 0`, then `phi S = 0`. -/
theorem phi_eq_zero_of_proper_zero_cut {n : Nat} (S : CausalSystem n) (A : State n)
    (hProp : isProperCut A = true)
    (hZero : cutDiscrepancy S A = 0) :
    phi S = 0 := by
  unfold phi
  have hMemCut : A ∈ properCuts n := by
    unfold properCuts
    rw [List.mem_filter]
    exact ⟨mem_allStates A, hProp⟩
  have hMemVal : cutDiscrepancy S A ∈ (properCuts n).map (cutDiscrepancy S) :=
    List.mem_map.mpr ⟨A, hMemCut, rfl⟩
  have hLe : minList ((properCuts n).map (cutDiscrepancy S)) ≤ cutDiscrepancy S A :=
    minList_le_of_mem hMemVal
  omega

/-- Singleton cut `A = {s}`: cuts all outgoing edges from node `s` to `Fin n \ {s}`. -/
def singletonCut {n : Nat} (s : Fin n) : State n :=
  fun k => decide (k = s)

/-- If `n ≥ 2`, any singleton cut `{s}` is a proper bipartition. -/
theorem isProperCut_singleton {n : Nat} (hn : n ≥ 2) (s : Fin n) :
    isProperCut (singletonCut s) = true := by
  unfold isProperCut
  rw [Bool.and_eq_true]
  constructor
  · rw [List.any_eq_true]
    refine ⟨s, List.mem_finRange s, ?_⟩
    simp [singletonCut]
  · rw [List.any_eq_true]
    -- Pick a node distinct from `s`: if `s.val = 0`, pick `1`, else pick `0`.
    by_cases hs0 : s.val = 0
    · let other : Fin n := ⟨1, by omega⟩
      refine ⟨other, List.mem_finRange other, ?_⟩
      have hne : other ≠ s := by
        intro heq
        have hval : (1 : Nat) = s.val := congrArg Fin.val heq
        omega
      simp [singletonCut, hne]
    · let other : Fin n := ⟨0, by omega⟩
      refine ⟨other, List.mem_finRange other, ?_⟩
      have hne : other ≠ s := by
        intro heq
        have hval : (0 : Nat) = s.val := congrArg Fin.val heq
        omega
      simp [singletonCut, hne]

/-- If `x'` agrees with `x` outside `{s}`, then either `x' = x` or `x' = flipBit x s`. -/
theorem eq_or_flip_of_agreesOutside_singleton {n : Nat} (s : Fin n) (x x' : State n)
    (hAgree : agreesOutside (singletonCut s) x x' = true) :
    x' = x ∨ x' = flipBit x s := by
  have hOther : ∀ k : Fin n, k ≠ s → x' k = x k := by
    intro k hne
    unfold agreesOutside at hAgree
    rw [List.all_eq_true] at hAgree
    have hk := hAgree k (List.mem_finRange k)
    have hSing : singletonCut s k = false := by simp [singletonCut, hne]
    simp [hSing] at hk
    exact hk
  by_cases hs : x' s = x s
  · left
    funext k
    by_cases hk : k = s
    · subst hk; exact hs
    · exact hOther k hk
  · right
    funext k
    unfold flipBit
    by_cases hk : k = s
    · subst hk
      simp only [↓reduceIte]
      cases h1 : x' k <;> cases h2 : x k <;> simp_all
    · simp only [hk, ↓reduceIte]
      exact hOther k hk

/-! ## 1. Universal Feedforward Theorem (`Φ = 0` for any acyclic network of any size `n ≥ 2`) -/

/-- A causal system is **feedforward** (acyclic) if its nodes admit a topological ranking
`rank : Fin n → Nat` such that every effective causal edge goes strictly forward in rank. -/
def IsFeedforward {n : Nat} (S : CausalSystem n) : Prop :=
  ∃ rank : Fin n → Nat, ∀ i j : Fin n, EffectiveEdge S i j → rank i < rank j

/-- Every non-empty `Fin n` has a node maximizing `rank`. -/
theorem exists_max_rank {n : Nat} (hn : n ≥ 1) (rank : Fin n → Nat) :
    ∃ s : Fin n, ∀ j : Fin n, rank j ≤ rank s := by
  induction n with
  | zero => omega
  | succ m ih =>
    cases m with
    | zero =>
      refine ⟨⟨0, by omega⟩, fun j => ?_⟩
      have : j = ⟨0, by omega⟩ := by ext; omega
      rw [this]
      exact Nat.le_refl _
    | succ k =>
      let subRank : Fin (k + 1) → Nat := fun i => rank i.castSucc
      obtain ⟨s', hs'⟩ := ih (by omega) subRank
      let last : Fin (k + 2) := ⟨k + 1, by omega⟩
      by_cases hcmp : rank s'.castSucc ≤ rank last
      · refine ⟨last, fun j => ?_⟩
        by_cases hj : j.val < k + 1
        · let j' : Fin (k + 1) := ⟨j.val, hj⟩
          have hjEq : j'.castSucc = j := by ext; rfl
          rw [← hjEq]
          exact Nat.le_trans (hs' j') hcmp
        · have hjEq : j = last := by
            have hjLt := j.isLt
            apply Fin.ext
            show j.val = k + 1
            omega
          rw [hjEq]
          exact Nat.le_refl _
      · refine ⟨s'.castSucc, fun j => ?_⟩
        by_cases hj : j.val < k + 1
        · let j' : Fin (k + 1) := ⟨j.val, hj⟩
          have hjEq : j'.castSucc = j := by ext; rfl
          rw [← hjEq]
          exact hs' j'
        · have hjEq : j = last := by
            have hjLt := j.isLt
            apply Fin.ext
            show j.val = k + 1
            omega
          rw [hjEq]
          omega

/-- **Universal Feedforward Theorem (Tononi / IIT)**:
For *any* `n ≥ 2` and *any* feedforward (acyclic) `n`-node binary causal system `S`,
its integrated information is **identically zero**: `Φ(S) = 0`. -/
theorem feedforward_phi_zero {n : Nat} (hn : n ≥ 2) (S : CausalSystem n)
    (hFF : IsFeedforward S) :
    phi S = 0 := by
  obtain ⟨rank, hRank⟩ := hFF
  obtain ⟨s, hMax⟩ := exists_max_rank (by omega) rank
  apply phi_eq_zero_of_proper_zero_cut S (singletonCut s) (isProperCut_singleton hn s)
  apply cutDiscrepancy_eq_zero_of_no_cross_effect
  intro x x' hAgree j _hNotS
  have hCases := eq_or_flip_of_agreesOutside_singleton s x x' hAgree
  cases hCases with
  | inl heq => rw [heq]
  | inr hflip =>
    rw [hflip]
    cases decEq (S.step (flipBit x s) j) (S.step x j) with
    | isTrue heq => exact heq
    | isFalse hne =>
      have hEdge : EffectiveEdge S s j := ⟨x, hne⟩
      have hLt : rank s < rank j := hRank s j hEdge
      have hLe : rank j ≤ rank s := hMax j
      omega

/-- **Recurrence Necessity Theorem**:
Any system with `Φ(S) > 0` (`n ≥ 2`) cannot be feedforward — directed causal cycles
(recurrence) are mathematically necessary for positive integrated information. -/
theorem recurrent_necessary_for_phi_pos {n : Nat} (hn : n ≥ 2) (S : CausalSystem n)
    (hPos : phi S > 0) :
    ¬ IsFeedforward S := by
  intro hFF
  have hZero := feedforward_phi_zero hn S hFF
  omega

/-- **Disconnected / One-Way Partition Theorem**:
If a proper bipartition `A` has no effective causal edges from `A` to `B = ¬A`,
then `Φ(S) = 0`. -/
theorem no_outgoing_cut_phi_zero {n : Nat} (S : CausalSystem n) (A : State n)
    (hProp : isProperCut A = true)
    (hNoOut : ∀ x x' : State n, agreesOutside A x x' = true →
      ∀ j : Fin n, A j = false → S.step x' j = S.step x j) :
    phi S = 0 :=
  phi_eq_zero_of_proper_zero_cut S A hProp
    (cutDiscrepancy_eq_zero_of_no_cross_effect S A hNoOut)


/-! ## 2. Concrete Systems: Feedforward vs Minimal Recurrent Loops -/

/-- 2-node strictly feedforward COPY network (`node 0 → node 1`):
`node 0` stays constant (`false`), `node 1` deterministically copies `node 0`.
Models a pure stimulus→action lookup with zero feedback. -/
def feedforwardCopy2 : CausalSystem 2 where
  step x := fun i =>
    match i.val with
    | 0 => false
    | _ => x ⟨0, by omega⟩

/-- 2-node bidirectional recurrent COPY-SWAP loop (`node 0 ↔ node 1`):
each node copies the other's previous state. -/
def recurrentCopyLoop2 : CausalSystem 2 where
  step x := fun i =>
    match i.val with
    | 0 => x ⟨1, by omega⟩
    | _ => x ⟨0, by omega⟩

/-- 3-node recurrent XOR-ring (`0 → 1 → 2 → 0`, with `2` integrating `0 ^^ 1`):
every proper bipartition breaks at least one live causal dependency. -/
def recurrentXorRing3 : CausalSystem 3 where
  step x := fun i =>
    match i.val with
    | 0 => x ⟨2, by omega⟩
    | 1 => x ⟨0, by omega⟩
    | _ => xor (x ⟨0, by omega⟩) (x ⟨1, by omega⟩)

/-- `feedforwardCopy2` is strictly feedforward (`rank 0 = 0 < 1 = rank 1`), hence `Φ = 0`. -/
theorem feedforwardCopy2_phi_zero : phi feedforwardCopy2 = 0 := by
  decide

/-- The minimal 2-node recurrent loop has strictly positive integrated information (`Φ = 4`). -/
theorem recurrentCopyLoop2_phi_pos : phi recurrentCopyLoop2 = 4 ∧ phi recurrentCopyLoop2 > 0 := by
  decide

/-- The 3-node recurrent XOR ring has strictly positive integrated information (`Φ = 8`). -/
theorem recurrentXorRing3_phi_pos : phi recurrentXorRing3 = 8 ∧ phi recurrentXorRing3 > 0 := by
  decide +kernel

/-- Corollary: `recurrentCopyLoop2` is provably *not* feedforward. -/
theorem recurrentCopyLoop2_not_feedforward : ¬ IsFeedforward recurrentCopyLoop2 :=
  recurrent_necessary_for_phi_pos (by omega) recurrentCopyLoop2 recurrentCopyLoop2_phi_pos.2


/-! ## 3. Formalizing `Φ*` (`Organism.Metrics`) & Its Separation From IIT `Φ` -/

/-- Exact empirical counts on a discrete `(focus, action)` trace, matching the
frequencies computed in `Organism.Metrics.mutual_information/2`. -/
def jointCount [DecidableEq α] [DecidableEq β] (trace : List (α × β)) (a : α) (b : β) : Nat :=
  (trace.filter fun p => decide (p.1 = a ∧ p.2 = b)).length

def fstCount [DecidableEq α] (trace : List (α × β)) (a : α) : Nat :=
  (trace.filter fun p => decide (p.1 = a)).length

def sndCount [DecidableEq β] (trace : List (α × β)) (b : β) : Nat :=
  (trace.filter fun p => decide (p.2 = b)).length

/-- Exact discrete statistical independence of `focus` and `action` on an empirical trace:
`P(f, a) = P(f) · P(a)` cleared of denominators (`count(f, a) · N = count(f) · count(a)`).
This holds if and only if Shannon mutual information `I(focus; action) = 0`. -/
def EmpiricallyIndependent [DecidableEq α] [DecidableEq β] (trace : List (α × β)) : Prop :=
  ∀ a b, jointCount trace a b * trace.length = fstCount trace a * sndCount trace b

/-- **Death-Collapse Theorem (matches `Organism.Metrics` docstring)**:
When behavior collapses to a single repeated action `b₀` (as near death), focus and action
are empirically independent (`P(f, a) = P(f) · P(a)` for all `f, a`), forcing `Φ* = 0`. -/
theorem constant_action_independent [DecidableEq α] [DecidableEq β]
    (trace : List (α × β)) (b₀ : β)
    (hConst : ∀ p ∈ trace, p.2 = b₀) :
    EmpiricallyIndependent trace := by
  intro a b
  unfold jointCount fstCount sndCount
  by_cases hb : b = b₀
  · subst hb
    have hJoint : trace.filter (fun p => decide (p.1 = a ∧ p.2 = b)) =
        trace.filter (fun p => decide (p.1 = a)) := by
      induction trace with
      | nil => rfl
      | cons p ps ih =>
        have hp : p.2 = b := hConst p List.mem_cons_self
        have ih' := ih (fun q hq => hConst q (List.mem_cons_of_mem p hq))
        simp only [List.filter_cons, hp, and_true]
        rw [ih']
    have hSnd : trace.filter (fun p => decide (p.2 = b)) = trace := by
      rw [List.filter_eq_self]
      intro p hp
      simp [hConst p hp]
    rw [hSnd, hJoint]
  · have hSnd : trace.filter (fun p => decide (p.2 = b)) = [] := by
      rw [List.filter_eq_nil_iff]
      intro p hp
      have hne : p.2 ≠ b := by rw [hConst p hp]; exact Ne.symm hb
      simp [hne]
    have hJoint : trace.filter (fun p => decide (p.1 = a ∧ p.2 = b)) = [] := by
      rw [List.filter_eq_nil_iff]
      intro p hp
      have hne : p.2 ≠ b := by rw [hConst p hp]; exact Ne.symm hb
      simp [hne]
    rw [hSnd, hJoint]
    simp

/-- **Separation Theorem (`Φ*` Proxy ≠ IIT `Φ`)**:
Consider `feedforwardCopy2` observed as `(focus = x 0, action = (step x) 1)` across the
two input states `s₀(0) = false` and `s₁(0) = true`:
1. Its IIT integrated information is **strictly zero**: `Φ(feedforwardCopy2) = 0`.
2. Yet its input→action trace `[(false, false), (true, true)]` is **maximally coupled**
   (bijective / strictly dependent: `count(true, true) · 2 = 2 ≠ 1 = count(true) · count(true)`,
   yielding `I(focus; action) = 1.0` bit — the maximum possible for binary symbols).

This turns the methodological caveat in `organism/lib/organism/metrics.ex` into a
machine-checked theorem: high `Φ*` does not imply `Φ > 0`. -/
theorem feedforward_maximal_coupling_zero_phi :
    let sFalse : State 2 := fun _ => false
    let sTrue  : State 2 := fun _ => true
    let trace : List (Bool × Bool) :=
      [ (sFalse ⟨0, by omega⟩, feedforwardCopy2.step sFalse ⟨1, by omega⟩),
        (sTrue  ⟨0, by omega⟩, feedforwardCopy2.step sTrue  ⟨1, by omega⟩) ]
    phi feedforwardCopy2 = 0 ∧
    trace = [(false, false), (true, true)] ∧
    jointCount trace true true * trace.length ≠ fstCount trace true * sndCount trace true := by
  decide

end OrganismFormal.IIT
