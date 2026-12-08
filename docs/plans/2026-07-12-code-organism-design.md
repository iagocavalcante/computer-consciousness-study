# Code Organism — Design

**Date:** 2026-07-12
**Author:** Iago Cavalcante (design assisted)
**Status:** Approved for implementation (experiment-complete v1)

## 1. Purpose

Turn the reactive `cognitive_agent` (a cognitive *agent* that runs once per call)
into an autonomous *organism*: a system that runs continuously on its own clock,
maintains itself against decay (homeostasis/metabolism), senses and acts in an
environment, and **dies** if it stops maintaining itself.

The organism is not a demo. It is an instrument for a falsifiable claim:

> **Global Workspace ignition causally improves autonomy (survival).**

We test this by comparing an **intact** organism (workspace broadcasts to all
organs) against an **ablated** organism (identical body, workspace disabled) on
identical seeded worlds, and measuring lifespan.

## 2. Three pillars (fixed)

1. **Autonomous mind** — heartbeat + metabolism + homeostatic drives. Reuses the
   Global Workspace Theory structure of `cognitive_agent`.
2. **Gridworld** — a deterministic 2D world with food (energy) and hazards. The
   organism must forage or die. Fully reproducible.
3. **Core claim** — GWT ignition drives survival, tested by ablation.

## 3. What makes it alive (organism, not agent)

- **Heartbeat.** A process ticks on its own (~100 ms). Each tick, `energy`
  drains. Doing nothing is fatal.
- **Homeostatic drives** (internal variables kept in a comfort band):
  - `energy` (0–100): drains each tick, refilled by eating food.
  - `arousal`: spikes near hazards, decays over time.
  - `novelty_hunger`: rises when re-visiting seen cells (boredom), falls on
    encountering new cells.
- **Interoception.** Each drive outside its band emits an internal stimulus that
  competes for the global workspace *exactly like external perceptions*. Hunger
  competes with a nearby hazard for the organism's single focus.
- **Death & rebirth.** `energy` reaching 0 stops the life process. Under OTP a
  supervisor observes the death; a fresh organism can be restarted ("let it
  crash" as literal mortality). Lifespan (ticks) is the primary metric.

**Per-tick loop:** sense (world + interoception) → attention competition →
workspace ignition → broadcast winner selects an action → act on world →
metabolism updates.

## 4. Architecture

### 4.1 Determinism decision (important correction)

The original plan said "reuse the `cognitive_agent` organs unchanged." Reading
them showed this **breaks reproducibility**: `Attention` decays on a wall-clock
`Process.send_after(500ms)` timer, `Workspace` broadcasts asynchronously via
Phoenix PubSub, and both stamp `DateTime.utc_now()`. Two runs of the same seed
would diverge, invalidating the paired-seed experiment.

**Resolution (no hack):** keep the *theory and structure* of the organs (GWT
ignition, salience competition, 7±2 working memory, metacognitive monitoring)
but implement the organism's per-tick cognition as a **deterministic functional
core** — a pure `tick/1` threading a seeded PRNG, with ignition resolved
*synchronously within the tick*. The OTP process shell owns only the wall-clock
heartbeat and mortality; it calls the pure core. This yields perfect
reproducibility and clean, timing-free unit tests. The existing `cognitive_agent`
is untouched; the organism is a new sibling app that borrows its ideas.

### 4.2 Functional core / process shell split

```
Organism.World       (GenServer)  shared grid; deterministic given seed
Organism.Life        (GenServer)  heartbeat timer + mortality; owns organism state
Organism.Mind        (pure)       tick(state, percept, rng) -> {state', action, rng'}
   ├── Organism.Interoception (pure)  drives -> internal stimuli
   ├── Organism.Sensorium     (pure)  world cells -> external stimuli
   ├── Organism.Attention     (pure)  salience competition -> single winner
   ├── Organism.Workspace     (pure)  ignition/broadcast to organs (or bypass if ablated)
   ├── Organism.WorkingMemory (pure)  7±2 buffer, updated from broadcast
   ├── Organism.Metabolism    (pure)  energy/arousal/novelty update rules
   └── Organism.Motor         (pure)  broadcast content -> action (move/eat/flee/rest)
```

- **Pure modules** take and return plain data (maps/structs) + a PRNG state.
  No `DateTime`, no timers, no PubSub, no process dictionary.
- **`Organism.Life`** is the only thing with a timer. Each `:tick` it: pulls the
  local percept from `World`, calls `Mind.tick/3`, applies the returned action to
  `World`, updates its held state, logs the tick, and checks the death condition.
- **`Organism.World`** resolves actions deterministically (move, eat food →
  energy, step on hazard → damage). Given a seed it lays out food/hazards
  reproducibly with a seeded PRNG.

### 4.3 The ablation switch

`config.workspace` ∈ `{:enabled, :disabled}`.

- **enabled:** attention winner → `Workspace.ignite` → broadcast integrated
  content to WorkingMemory + Metacognition + Motor. Motor decides using the
  *broadcast* (which can combine current winner with working-memory context).
- **disabled:** attention winner → Motor directly. No broadcast, no integration;
  WorkingMemory and Metacognition receive nothing. Same body, no ignition.

This one flag is the independent variable of the experiment.

## 5. Experiment

**Conditions:** intact (`workspace: :enabled`) vs ablated (`:disabled`).

**Protocol:** N fixed seeds (default 100). Per seed, generate one identical world
and run both conditions from the same start state and same PRNG seed.
Deterministic end-to-end.

**Primary metric:** lifespan in ticks (paired across seeds → Wilcoxon signed-rank,
report effect size and median difference).

**Secondary metrics** (per-tick JSONL log):
- food collected, hazard hits, mean/final energy
- ignition rate (intact only)
- Φ* integration proxy: mutual information between organ states over a sliding
  window; expected higher in intact, expected to collapse in the final ticks
  before death
- behavioral markers: exploration entropy; hazard-cluster avoidance over time

**Hypothesis / falsifiability:** intact organisms live significantly longer,
*especially* in worlds that require integration (a hazard between organism and
food, so the organism must hold "hungry" AND "danger there" together to route
around). If ablation matches intact, the workspace is not earning its keep — a
real, reportable negative result.

**Worlds are parameterized** by difficulty: `sparse` (food far), `hazardous`
(hazards between food), `mixed`. The integration effect is predicted strongest in
`hazardous`.

## 6. Deliverables

- `organism/` — new Mix app (sibling of `cognitive_agent/`).
- `mix run experiments/ignition_ablation.exs --seeds 100 --world hazardous`
  → writes `results/*.jsonl` + a summary table (median lifespan per condition,
  Wilcoxon p, effect size).
- Terminal visualizer: `mix run experiments/watch.exs --seed 42` — watch one
  organism live and die (for paper figures + intuition).
- `organism/REPLICATION.md` — exact commands, expected runtime, stats script,
  Elixir/OTP versions, pinned `mix.lock`.
- `resources/artificial-life-reading-list.md` — autopoiesis, homeostasis, active
  inference, artificial life, agency (see §7).
- `download-papers.sh` extended for the open-access additions.

## 7. New references (organism framing)

- **Autopoiesis / life:** Maturana & Varela, *Autopoiesis and Cognition* (1980);
  Varela, Thompson & Rosch, *The Embodied Mind* (1991).
- **Homeostasis as root of cognition:** Ashby, *Design for a Brain* (1952);
  Damasio, *The Feeling of What Happens* (1999).
- **Active inference / free energy:** Friston (2010), "The free-energy principle"
  (open access) — formal cousin of the homeostatic-drive design.
- **Artificial life:** Ray, *Tierra* (1991); Ofria & Wilke, *Avida* (2004);
  Bedau et al., "Open Problems in Artificial Life" (2000, open access); Chan,
  *Lenia* (2019, arXiv).
- **Agency / enaction:** Barandiaran, Di Paolo & Rohde, "Defining Agency" (2009,
  open access).
- **GWT ignition (already in repo):** Baars (2002); Dehaene et al. (2011).

## 8. Testing strategy (TDD)

Because the core is pure, every rule is unit-testable without timing:

- `Metabolism`: energy drains by exactly the tick cost; eating adds the food
  value clamped to 100; death at 0.
- `Sensorium`/`Interoception`: known world + drives → expected stimuli/saliences.
- `Attention`: highest effective salience wins; ties broken deterministically by
  the seeded PRNG.
- `Workspace`: enabled broadcasts to all organs; disabled integrates nothing.
- `Mind.tick/3`: full deterministic step — same input → identical output.
- `World`: same seed → identical layout; action resolution is exact.
- **Reproducibility test:** two full runs with the same seed produce byte-identical
  tick logs (this test *is* the reproducibility guarantee).
- **Ablation smoke test:** on a hand-built world requiring a detour, intact
  survives and ablated dies (fast, deterministic sanity check of the whole claim).

## 9. Out of scope (v1, YAGNI)

- Multiple organisms / society (World is already a shared process, so this is a
  later add with no rework).
- LLM-in-the-loop cognition (the LLM agent stays a separate track).
- Evolution/reproduction/mutation.
- Full IIT Φ (we use the Φ* proxy).
- Learning beyond simple memory-driven behavior (no gradient training in v1).
```
