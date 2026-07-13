# Replication — Ignition Ablation Experiment

This package reproduces the claim that **Global Workspace ignition causally
improves an organism's autonomy (survival)**, and its control: the advantage
appears only in worlds that *require integration*, not as a blanket benefit.

## Environment

- Elixir `~> 1.19`, Erlang/OTP 26+ (developed on Elixir 1.19.2 / OTP 28).
- No network access needed. One dependency (`jason`) is pinned in `mix.lock`.

```bash
cd organism
mix deps.get
mix test          # 34 tests, incl. the reproducibility guarantee
```

## Run the experiment

```bash
# 100 paired seeds per profile (a few seconds each)
mix run experiments/ignition_ablation.exs --seeds 100 --profile hazardous
mix run experiments/ignition_ablation.exs --seeds 100 --profile mixed
mix run experiments/ignition_ablation.exs --seeds 100 --profile sparse
```

Each run prints a summary and writes per-seed rows to
`results/<profile>_<n>seeds.jsonl` (one JSON object per line: seed, lifespans,
food, hazard hits, Φ\* for both conditions).

## Expected results (100 seeds)

The experiment is fully deterministic — the same seed set reproduces these
numbers exactly (byte-identical JSONL across repeated runs).

| profile     | intact median | ablated median | Wilcoxon z | p        | wins/ties/losses |
|-------------|---------------|----------------|------------|----------|------------------|
| `sparse`    | 167.0         | 167.0          | 0.0        | 1.0      | 0 / 100 / 0      |
| `mixed`     | 237.5         | 148.0          | −7.02      | < 1e-6   | 72 / 18 / 10     |
| `hazardous` | 178.5         | 143.0          | −6.16      | < 1e-6   | 76 / 12 / 12     |

Effect size (r = |z|/√n) is large in `mixed` (~0.70) and `hazardous` (~0.66).

**Interpretation.**

- `sparse` (food only, no hazards) is the **control**: nothing to integrate, so
  the workspace confers *no* advantage — a perfect 100/100 tie. This rules out a
  generic "the workspace is just more active" explanation.
- `mixed` and `hazardous` demand that the organism hold "I am hungry" and "there
  is danger there" together. The intact organism integrates them and routes
  around hazards (mean hazard hits ≈ 0.0 vs ≈ 1.3 ablated) while foraging more
  food; the ablated organism, unable to share signals across specialists,
  oscillates and takes damage.

## Why it is reproducible

`Organism.Rng` threads an explicit `:rand` state instead of using the process
dictionary, and the entire per-tick cognition (`Organism.Mind.step/2`) is a pure
function of `{Being, World}` — no wall-clock, no async messaging. The test
`test/organism/mind_test.exs` asserts two runs of the same seed produce
byte-identical logs; that test *is* the reproducibility guarantee.

## Watch a single organism (optional, for figures/intuition)

```bash
mix run experiments/watch.exs --seed 42 --profile hazardous          # intact
mix run experiments/watch.exs --seed 42 --profile hazardous --ablated # ablated
```

`@` organism, `*` food, `x` hazard, `·` visited. Watch energy drain and the
organism forage, avoid hazards, and eventually die.

## Re-analyze the JSONL yourself

Each line in `results/*.jsonl`:

```json
{"seed":1,"intact_lifespan":205,"ablated_lifespan":151,
 "intact_hazard_hits":0,"ablated_hazard_hits":2,
 "intact_phi_star":0.51,"ablated_phi_star":0.47, ...}
```

The paired `*_lifespan` columns are the inputs to the Wilcoxon signed-rank test
(`Organism.Stats.wilcoxon_signed_rank/2`), reproduced here so results can be
checked with any external stats tool (R `wilcox.test(paired=TRUE)`, SciPy
`scipy.stats.wilcoxon`).
```
