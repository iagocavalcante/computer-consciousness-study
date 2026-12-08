# Organism — a code organism

An autonomous, self-maintaining agent that **lives** in a gridworld: it runs on
its own clock, drains energy every tick, must forage or die, and senses its own
body (hunger, fear, boredom) as stimuli that compete for a Global Workspace on
equal footing with what it perceives outside.

It is the *organism* counterpart to the reactive `../cognitive_agent`. Where that
agent runs once per call, this one has a metabolism and a heartbeat — doing
nothing is fatal.

It is also an **instrument** for a falsifiable claim from the consciousness
study:

> **Global Workspace ignition causally improves autonomy (survival).**

We test it by ablation: two organisms with identical bodies, differing only in
whether the workspace broadcasts (`:enabled`) or not (`:disabled`), on identical
seeded worlds. See [`REPLICATION.md`](REPLICATION.md) for the headline result
(intact organisms live significantly longer — but *only* in worlds that require
integrating hunger with danger; in hazard-free worlds the two tie exactly).

## Design

Full design and rationale: [`../docs/plans/2026-07-12-code-organism-design.md`](../docs/plans/2026-07-12-code-organism-design.md).

The architecture is a **pure functional core** (deterministic, reproducible,
timing-free) inside a thin **process shell** (the only thing with a wall clock):

```
Organism.Life        GenServer: heartbeat + OTP mortality (real-time observation)
Organism.Simulation  plays a whole life instantly (used by the experiment + tests)
Organism.Mind.step/2 one pure tick: drain → perceive → attend → ignite → remember → act → resolve
  ├── Metabolism      energy/arousal/novelty rules; death
  ├── Interoception   drives  -> internal stimuli
  ├── Sensorium       world   -> external stimuli
  ├── Attention       salience competition -> single focus
  ├── Workspace       GWT ignition / ablation switch
  ├── WorkingMemory   7±2 buffer of broadcast content (temporal context)
  └── Motor           broadcast -> action (move / eat / flee / explore)
Organism.World        deterministic gridworld (food, hazards, profiles)
Organism.Rng          explicitly-threaded PRNG (reproducibility backbone)
Organism.Stats        Wilcoxon signed-rank + descriptives
Organism.Metrics      Φ* integration proxy (focus↔action mutual information)
```

## Quick start

```bash
mix deps.get
mix test

# run the experiment
mix run experiments/ignition_ablation.exs --seeds 100 --profile hazardous

# watch one organism live and die
mix run experiments/watch.exs --seed 42 --profile hazardous
```

```elixir
# or bring one to life interactively (iex -S mix)
{:ok, pid} = Organism.spawn_life(seed: 42, tick_ms: 50)
Organism.Life.snapshot(pid)
#=> %{age: 12, pos: {11, 8}, energy: 91.0, arousal: 0.0, novelty_hunger: 0.2, alive: true}
```

## Scope

v1 is experiment-complete: metabolism, drives, gridworld, the reused GWT organs,
the ablation experiment with statistics and a Φ* proxy, a live process, and a
visualizer. Deliberately out of scope (see design doc §9): multiple organisms,
LLM-in-the-loop cognition, evolution/reproduction, and full IIT Φ.

## License

MIT
