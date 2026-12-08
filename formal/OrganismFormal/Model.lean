/-!
# Formal Model of `Organism` (Global Workspace Theory Core)

A pure, exact-arithmetic Lean 4 mirror of the core cognitive-metabolic modules in
`../organism/lib/organism/`:

- `Organism.World` (`step`, `clamp`)
- `Organism.Workspace` (`broadcast`, `:enabled` vs `:disabled` ablation switch)
- `Organism.WorkingMemory` (`update`, capacity-bounded hazard buffer)
- `Organism.Motor` (`decide`, `forage`, `flee`, `explore`, `moveSafely`)
- `Organism.Metabolism` (`drain`, `resolve`, `dead?`)

Continuous values (energy, salience, thresholds) are represented as exact integers
(`Int`, e.g., milli-units where `1.0 ↔ 1000`, `0.25 ↔ 250`, `100.0 ↔ 100000`) so all
proofs are free of floating-point rounding ambiguity and hold universally for arbitrary
parameter choices.
-/

namespace OrganismFormal

/-- Orthogonal movement directions, matching `@dirs [:north, :south, :east, :west]`. -/
inductive Dir where
  | north
  | south
  | east
  | west
  deriving DecidableEq, Repr, Inhabited

def Dir.all : List Dir := [.north, .south, .east, .west]

def Dir.perpendiculars : Dir → List Dir
  | .north => [.east, .west]
  | .south => [.east, .west]
  | .east  => [.north, .south]
  | .west  => [.north, .south]

def Dir.opposite : Dir → Dir
  | .north => .south
  | .south => .north
  | .east  => .west
  | .west  => .east

/-- 2D grid position `{x, y}`. -/
abbrev Pos := Int × Int

/-- Grid dimensions and food presence at a cell, mirroring `Organism.World`. -/
structure Grid where
  width : Int
  height : Int
  deriving DecidableEq, Repr

def clampInt (v lo hi : Int) : Int :=
  min hi (max lo v)

/-- Clamp a coordinate into `[0, width - 1] × [0, height - 1]`. -/
def Grid.clamp (g : Grid) (p : Pos) : Pos :=
  (clampInt p.1 0 (g.width - 1), clampInt p.2 0 (g.height - 1))

/-- Apply a direction to a position, clamped to grid bounds (`Organism.World.step/3`). -/
def Grid.step (g : Grid) (p : Pos) (d : Dir) : Pos :=
  let (dx, dy) := match d with
    | .north => (0, -1)
    | .south => (0, 1)
    | .east  => (1, 0)
    | .west  => (-1, 0)
  g.clamp (p.1 + dx, p.2 + dy)

def manhattan (a b : Pos) : Int :=
  Int.ofNat (a.1 - b.1).natAbs + Int.ofNat (a.2 - b.2).natAbs

/-- Stimulus types from `Interoception` and `Sensorium`. -/
inductive StimulusKind where
  | hunger
  | fear
  | boredom
  | food
  | hazard
  deriving DecidableEq, Repr

/-- A single internal or external stimulus competing for attention / workspace entry. -/
structure Stimulus where
  kind : StimulusKind
  salience : Int
  dir : Option Dir := none
  cell : Option Pos := none
  deriving DecidableEq, Repr

/-- The ablation switch in `Organism.Workspace`. -/
inductive WorkspaceMode where
  | enabled
  | disabled
  deriving DecidableEq, Repr

/-- Output of `Organism.Workspace.broadcast/3`. -/
structure Broadcast where
  focus : Option Stimulus
  conscious : List Stimulus
  ignited : Bool
  deriving DecidableEq, Repr

/-- Mirrors `Organism.Workspace.ensure_member/2`. -/
def ensureMember (xs : List Stimulus) : Option Stimulus → List Stimulus
  | none => xs
  | some w => if w ∈ xs then xs else w :: xs

/-- Mirrors `Organism.Workspace.broadcast/3`. -/
def broadcast (mode : WorkspaceMode) (threshold : Int)
    (stimuli : List Stimulus) (winner : Option Stimulus) : Broadcast :=
  match mode with
  | .enabled =>
    let above := stimuli.filter (fun s => decide (s.salience ≥ threshold))
    let conscious := ensureMember above winner
    { focus := winner, conscious := conscious, ignited := !conscious.isEmpty }
  | .disabled =>
    let conscious := match winner with | none => [] | some w => [w]
    { focus := winner, conscious := conscious, ignited := false }

/-- Extract hazard cells carried in a conscious ensemble. -/
def consciousHazardCells (conscious : List Stimulus) : List Pos :=
  conscious.filterMap fun s =>
    match s.kind, s.cell with
    | .hazard, some c => some c
    | _, _ => none

/-- Order-preserving deduplication (keeps first occurrence), matching `Enum.uniq_by/2`. -/
def dedupAux [BEq α] (seen : List α) : List α → List α
  | [] => []
  | x :: xs =>
    if seen.contains x then dedupAux seen xs
    else x :: dedupAux (x :: seen) xs

def dedup [BEq α] (xs : List α) : List α :=
  dedupAux [] xs

/-- Mirrors `Organism.WorkingMemory.update/2`, tracking the ordered buffer of hazard cells. -/
def updateWorkingMemory (mode : WorkspaceMode) (capacity : Nat)
    (wm : List Pos) (b : Broadcast) : List Pos :=
  match mode with
  | .disabled => wm
  | .enabled =>
    let newCells := consciousHazardCells b.conscious
    (dedup (newCells ++ wm)).take capacity

/-- Motor actions (`Organism.Motor.action`). -/
inductive Action where
  | eat
  | rest
  | move (dir : Dir)
  deriving DecidableEq, Repr

inductive Intent where
  | flee
  | forage
  | explore
  deriving DecidableEq, Repr

def intentOf : StimulusKind → Intent
  | .fear    => .flee
  | .hazard  => .flee
  | .hunger  => .forage
  | .food    => .forage
  | .boredom => .explore

/-- Combined avoidance set: conscious hazards plus remembered hazards in working memory. -/
def avoidCells (b : Broadcast) (wm : List Pos) : List Pos :=
  consciousHazardCells b.conscious ++ wm

/-- Mirrors `Organism.Motor.food_dir/1`. -/
def foodDir (conscious : List Stimulus) : Option Dir :=
  (conscious.filterMap fun s =>
    match s.kind, s.dir with
    | .food, some d => some d
    | _, _ => none).head?

/-- Mirrors `Organism.Motor.min_dist/2`. -/
def minDist (p : Pos) : List Pos → Int
  | [] => 999
  | a :: rest => rest.foldl (fun acc c => min acc (manhattan p c)) (manhattan p a)

/-- Stable insertion sort ascending by integer key (matches Elixir's stable `Enum.sort_by`).
Because `x` precedes `y` in the input list, ties (`key x = key y`) must keep `x` first (`≤`). -/
def insertBy (key : α → Int) (x : α) : List α → List α
  | [] => [x]
  | y :: ys =>
    if key x ≤ key y then x :: y :: ys
    else y :: insertBy key x ys

def stableSortBy (key : α → Int) : List α → List α
  | [] => []
  | x :: xs => insertBy key x (stableSortBy key xs)

/-- Mirrors `Organism.Motor.move_safely/4`.
Because every `preferred` list contains distinct directions, the first safe direction is
always uniquely chosen (or `:rest` if every preferred direction enters an avoided cell). -/
def moveSafely (g : Grid) (pos : Pos) (preferred : List Dir) (avoid : List Pos) : Action :=
  match preferred.filter (fun d => !(avoid.contains (g.step pos d))) with
  | [] => .rest
  | d :: _ => .move d

def exploreAction (g : Grid) (pos : Pos) (visited : List Pos) (avoid : List Pos) : Action :=
  let unvisited := Dir.all.filter fun d =>
    let cell := g.step pos d
    cell != pos && !(visited.contains cell)
  let preferred := if unvisited.isEmpty then Dir.all else unvisited
  moveSafely g pos preferred avoid

def forageAction (g : Grid) (pos : Pos) (visited : List Pos)
    (b : Broadcast) (avoid : List Pos) : Action :=
  match foodDir b.conscious with
  | none => exploreAction g pos visited avoid
  | some dir =>
    let preferred := [dir] ++ dir.perpendiculars ++ [dir.opposite]
    moveSafely g pos preferred avoid

def fleeAction (g : Grid) (pos : Pos) (avoid : List Pos) : Action :=
  let movable := Dir.all.filter (fun d => g.step pos d != pos)
  let ranked := stableSortBy (fun d => -(minDist (g.step pos d) avoid)) movable
  moveSafely g pos ranked avoid

/-- Mirrors `Organism.Motor.decide/3`. -/
def motorDecide (g : Grid) (pos : Pos) (foodHere : Bool) (visited : List Pos)
    (wm : List Pos) (b : Broadcast) : Action :=
  if foodHere then
    .eat
  else
    match b.focus with
    | none => .rest
    | some focus =>
      let avoid := avoidCells b wm
      match intentOf focus.kind with
      | .flee    => fleeAction g pos avoid
      | .forage  => forageAction g pos visited b avoid
      | .explore => exploreAction g pos visited avoid

/-- Pure metabolic state mirroring `Organism.Metabolism`. -/
structure MetabolicConfig where
  tickCost : Int
  maxEnergy : Int
  hazardDamage : Int
  deriving DecidableEq, Repr

structure MetabolicState where
  energy : Int
  age : Nat
  deriving DecidableEq, Repr

def drain (cfg : MetabolicConfig) (s : MetabolicState) : MetabolicState :=
  { energy := s.energy - cfg.tickCost, age := s.age + 1 }

def resolveEnergy (cfg : MetabolicConfig) (s : MetabolicState)
    (ate : Option Int) (hitHazard : Bool) : MetabolicState :=
  let e1 := match ate with | none => s.energy | some v => s.energy + v
  let e2 := if hitHazard then e1 - cfg.hazardDamage else e1
  { s with energy := clampInt e2 0 cfg.maxEnergy }

def isDead (s : MetabolicState) : Bool :=
  decide (s.energy ≤ 0)

/-- One starvation tick (drain, then if still alive resolve with `ate = none`). -/
def starveTick (cfg : MetabolicConfig) (hitHazard : Bool) (s : MetabolicState) : MetabolicState :=
  let s1 := drain cfg s
  if isDead s1 then s1 else resolveEnergy cfg s1 none hitHazard

/-- Iterate `n` ticks without food (given per-tick hazard flags). -/
def starveRun (cfg : MetabolicConfig) (s : MetabolicState) : List Bool → MetabolicState
  | [] => s
  | h :: hs => starveRun cfg (starveTick cfg h s) hs

end OrganismFormal
