# Computer and Consciousness Study

A comprehensive study exploring the intersection of computer science, neuroscience, and philosophy of mind.

## Structure

```
computer-consciousness-study/
├── 01-fundamentals/           # Core concepts and definitions
├── 02-philosophy-of-mind/     # Philosophical frameworks
├── 03-neuroscience/           # Brain science foundations
├── 04-artificial-intelligence/# AI and machine consciousness
├── 05-information-theory/     # Information-theoretic approaches
├── 06-quantum-consciousness/  # Quantum theories of mind
├── 07-integrated-information-theory/ # Tononi's IIT
├── 08-global-workspace-theory/       # Baars' GWT
├── 09-embodied-cognition/    # Embodied and enactive approaches
├── 10-ethical-implications/  # Ethics of machine consciousness
└── resources/                # Bibliographies and reading lists
```

## Key Questions

1. What is consciousness? Can it be defined computationally?
2. Can machines be conscious? What would that mean?
3. Is the brain a computer? If so, what kind?
4. What is the relationship between information and consciousness?
5. What are the ethical implications of creating conscious machines?

## Runnable implementations

The study is paired with working code that operationalizes the theories:

- **`cognitive_agent/`** — a brain-inspired cognitive architecture (Global
  Workspace Theory + attention + memory + metacognition) in Elixir, with an
  LLM-enhanced variant. A reactive *agent*.
- **`organism/`** — an autonomous *organism*: the same GWT ideas given a
  metabolism and a heartbeat, living in a gridworld where it must forage or die.
  It doubles as a falsifiable experiment — *does Global Workspace ignition
  causally improve survival?* Answer (100 seeds): yes in worlds that require
  integration, and exactly tied when they don't. See
  [`organism/REPLICATION.md`](organism/REPLICATION.md) and the design in
  [`docs/plans/`](docs/plans/).
- **`formal/`** — a machine-checked **Lean 4** formalization (`sorry`-free) of
  `organism/`'s GWT core (hazard-avoidance safety, ablation counterexamples,
  exact control boundary, non-interference/reportability cut, mortality) and
  Integrated Information Theory (universal feedforward `Φ = 0`, recurrence
  necessity, and `Φ*` vs. `Φ` separation), differentially cross-checked
  tick-by-tick against Elixir via `organism-oracle`. See
  [`formal/README.md`](formal/README.md) and the plain-English study guide in
  [`docs/notes-lean-elixir-consciousness-guide.md`](docs/notes-lean-elixir-consciousness-guide.md).

## Getting Started

Start with `01-fundamentals/` for core definitions, then explore areas of interest. Each folder contains a README with key concepts and a curated reading list. For the artificial-life/autonomy angle behind `organism/`, see
[`resources/artificial-life-reading-list.md`](resources/artificial-life-reading-list.md).

## Contributing

This is a living document. Add notes, papers, and insights as you study.
