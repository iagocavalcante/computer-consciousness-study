# Artificial Life & Autonomy — Reading List

The core study (`../papers/`, `master-reading-list.md`) covers Global Workspace
Theory, IIT, attention, and LLMs. Turning *code into an organism* — something
autonomous and self-maintaining rather than a reactive agent — draws on a
different literature about **life, homeostasis, and agency**. This list collects
it, grouped by the question it answers, and maps each cluster to the `organism/`
implementation.

## What makes something alive? (Autopoiesis)

- **Maturana, H. & Varela, F. (1980).** *Autopoiesis and Cognition: The
  Realization of the Living.* — Life as a self-producing (autopoietic)
  organization that continuously regenerates its own components and boundary.
- **Varela, F., Thompson, E. & Rosch, E. (1991).** *The Embodied Mind.* —
  Enaction: cognition as the activity of an autonomous, embodied system bringing
  forth a world, not representing a pre-given one.
- **Bedau, M. et al. (2000).** "Open Problems in Artificial Life." *Artificial
  Life* 6(4). *(open access)* — The field's agenda; useful framing for what a
  "code organism" is and isn't.

→ *In `organism/`:* the metabolism + death condition (`Organism.Metabolism`,
`Being.energy → 0`) is a minimal self-maintenance requirement; the organism must
act to persist.

## Why cognition exists (Homeostasis)

- **Ashby, W. R. (1952).** *Design for a Brain.* — The origin of adaptive
  behaviour: a system regulates essential variables to stay within viable bounds
  (the "ultrastable" system). The direct ancestor of homeostatic drives.
- **Damasio, A. (1999).** *The Feeling of What Happens.* — Feelings and
  self-awareness grounded in the brain's mapping of body state; homeostasis as
  the root of consciousness.
- **Friston, K. (2010).** "The free-energy principle: a unified brain theory?"
  *Nature Reviews Neuroscience* 11. *(open access)* — Formal cousin of the
  homeostatic-drive design: organisms act to minimize surprise / keep
  interoceptive states in expected ranges (active inference).

→ *In `organism/`:* drives (`energy`, `arousal`, `novelty_hunger`) and
`Organism.Interoception` — the body's own state competes for attention and is the
*only* source of goals.

## Digital organisms & evolving code (Artificial Life proper)

- **Ray, T. (1991).** "An approach to the synthesis of life" (Tierra). — Programs
  that self-replicate and evolve in a virtual machine; open-ended digital
  evolution.
- **Ofria, C. & Wilke, C. (2004).** "Avida: A software platform for research in
  computational evolutionary biology." *Artificial Life* 10. — The standard
  digital-evolution platform; relevant if the study later adds reproduction.
- **Chan, B. W-C. (2019).** "Lenia — Biology of Artificial Life." *arXiv:1812.05433.*
  — Continuous cellular automata producing lifelike, self-organizing "creatures";
  a different substrate for the same question.

→ *In `organism/`:* out of scope for v1 (no reproduction/mutation), but the
shared-`World` process is designed so a population/evolution layer needs no
rework (design doc §9).

## Agency & autonomy (making the concept precise)

- **Barandiaran, X., Di Paolo, E. & Rohde, M. (2009).** "Defining Agency:
  Individuality, Normativity, Asymmetry, and Spatio-temporality in Action."
  *Adaptive Behavior* 17. *(open access)* — Criteria for when a system is an
  *agent* rather than merely reactive: individuality, interactional asymmetry,
  and norms of its own.
- **Di Paolo, E. (2005).** "Autopoiesis, adaptivity, teleology, agency."
  *Phenomenology and the Cognitive Sciences* 4. — Adds *adaptivity* to
  autopoiesis to recover genuine agency and value.

→ *In `organism/`:* the organism satisfies the "reactive vs autonomous"
distinction operationally — it has its own viability norm (survival) and acts on
the world on its own clock (`Organism.Life`).

## Global Workspace ignition (already in the repo — the experiment's basis)

- **Baars, B. (2002).** "The conscious access hypothesis." (`../papers/open-access/baars2002consciousaccess.pdf`)
- **Dehaene, S. et al. (2011).** "The Global Neuronal Workspace." (`../papers/arxiv/dehaene2011workspace.pdf`)

→ *In `organism/`:* `Organism.Workspace` (the ignition/ablation switch) and the
experiment testing whether ignition causally improves survival.

---

*Open-access PDFs (Friston 2010, Bedau 2000, Barandiaran 2009) can be fetched
with `../download-papers.sh` (see the "Artificial Life & Autonomy" section).
Books and paywalled articles are listed for library/DOI lookup.*
