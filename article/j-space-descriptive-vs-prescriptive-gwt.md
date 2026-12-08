# Draft insert: Descriptive vs. Prescriptive Global Workspaces

**Status:** merged into `cognitive-agent-llm.md` (§2.4, §6.4, §7, and References).
**Purpose:** situate CogAgent (and its autonomous companion, the *organism*)
against Anthropic's 2026 finding of an emergent global workspace inside Claude,
and add the comparison as a contribution.

Each block below is marked with its intended insertion point. Citations follow
the manuscript's existing APA style; new reference entries are collected at the
end for pasting into §References.

---

## INSERT AS §2.4 — Emergent Global Workspaces in Large Language Models

*(new subsection at the end of §2 Related Work, after §2.3)*

The architectures above, including our own, are **prescriptive**: they impose a
global workspace by design. A complementary and recent line of work is
**descriptive** — it asks whether a workspace *emerges* inside models that were
never built to have one. Anthropic's *Verbalizable Representations Form a Global
Workspace in Language Models* (Anthropic, 2026) reports that a large language
model (Claude) contains a small, causally privileged subspace of its activations
— informally, the "J-space" — that displays the functional signatures Global
Workspace Theory ascribes to conscious access. The subspace is identified with a
*Jacobian lens*, which corrects for representational change across layers and
projects internal signals onto vocabulary, exposing concepts the model is
processing but not emitting (for example, `ERROR` while reading buggy code, or
`injection` under a prompt-injection attack).

Three properties are reported that parallel GWT directly (Baars, 2002; Dehaene et
al., 2011): the contents of the subspace are **reportable** (when the model is
asked what it is attending to, it names J-space contents, whereas other
representations are markedly less reportable); the subspace is **limited in
capacity** (on the order of a few percent of activation variance); and its
contents **integrate downstream and causally steer behavior** (perturbing a
concept within the subspace changes the model's output far more often than
perturbing comparable directions outside it). Crucially, the authors frame the
result in terms of *access* consciousness and explicitly decline any claim about
*phenomenal* consciousness — the same distinction (Block, 1995; Chalmers, 1995)
that bounds our own claims (§5.3).

The evidence has acknowledged limits that temper the interpretation: the
experiments are confined to a single model family, the emergent "broadcast"
occurs within one forward pass and thus lacks the *recurrence* emphasized by
Global Neuronal Workspace accounts (Dehaene et al., 2011) and by IIT (Tononi &
Koch, 2015), and there is no direct evidence of the competing *encapsulated
specialist modules* that GWT posits. These caveats are informative for us: they
name exactly the structural commitments a prescriptive architecture can supply on
purpose.

---

## INSERT AS §6.4 — Prescriptive and Descriptive Workspaces Converge

*(new subsection in §6 Discussion, after §6.3)*

The emergence of a workspace-like structure inside a large language model
(Anthropic, 2026) and the hand-built workspace of CogAgent are two views of the
same hypothesis, and they are validated by the same experimental logic:
**intervene on the workspace and measure the downstream consequence.** Anthropic
perturb the emergent subspace and observe that the model's output changes; we can
disable the broadcast in our architecture and observe that behavior degrades.
That symmetry — descriptive discovery versus prescriptive construction — is worth
making explicit, because each view supplies what the other lacks. The descriptive
result shows the mechanism is not merely a modeling convenience but something that
arises under pressure at scale; the prescriptive architecture makes the mechanism
transparent, ablatable, and equipped with the recurrence and modular competition
that the emergent case cannot yet demonstrate.

To test the mechanism directly rather than by observation alone, we implemented an
autonomous companion to CogAgent — an *organism* that inhabits a deterministic
gridworld, carries a metabolism (energy drains each tick and must be replenished
by foraging), and senses its own drives interoceptively so that hunger, fear, and
boredom compete for the workspace on the same footing as external percepts. The
organism reuses CogAgent's global-workspace structure but resolves it as a pure,
deterministic function of state, which makes a controlled ablation possible: the
*intact* organism broadcasts the conscious ensemble to all subsystems, while the
*ablated* organism differs by a single switch — the workspace is disabled, so only
the single attentional winner is available downstream and no content accumulates
across time.

Across 100 paired seeds per world, holding the body fixed and varying only that
switch, ignition proved causally load-bearing for survival — but selectively. In
worlds that *require integration* (hazards interposed between the organism and
food, so that "I am hungry" and "there is danger there" must be held together),
intact organisms outlived ablated ones by a wide margin (median lifespan 178.5 vs.
143 ticks; Wilcoxon signed-rank *p* < 10⁻⁶, effect size *r* ≈ 0.66), and they did
so by the predicted mechanism: intact organisms averaged essentially zero hazard
collisions while foraging, whereas ablated organisms repeatedly walked into
hazards they could not hold in mind. In worlds with *no integration demand* (food
present, hazards absent), the two conditions were **exactly tied on every seed**.
This dissociation is the result's most important feature: the workspace confers no
generic advantage from simply being more active; it helps precisely when, and only
when, information from separate specialists must be combined. That is the
functional claim Global Workspace Theory makes, isolated and measured.

Read together with Anthropic (2026), the picture is coherent across scales and
methods. A workspace can be found emerging in a frontier model and built into a
small autonomous agent; in both, intervening on it changes behavior in the way GWT
predicts; and in neither does the functional result license a claim about
subjective experience. Our organism additionally exhibits the recurrence the
emergent case lacks — conscious contents accumulate across ticks as a short
temporal context — which we offer not as a claim of superiority but as a concrete
axis on which prescriptive and descriptive workspaces can be compared and, in
future work, aligned.

---

## APPEND TO §7 — Future Work (additional items)

*(add to the numbered future-work list in §7)*

6. **A reportability probe.** Following the J-lens reportability result (Anthropic,
   2026), instrument the agent to distinguish contents it could *report* (the
   broadcast set) from those it merely reacted to, and confirm that the ablated
   configuration has near-zero reportable state — an explicit-architecture analogue
   of the emergent finding.
7. **Recurrence as a variable.** Because the emergent workspace lacks recurrence
   while ours has it, systematically vary the depth of temporal accumulation and
   measure its effect on integration-dependent behavior.

---

## NEW REFERENCE ENTRIES (paste into §References, alphabetized)

Anthropic. (2026). *Verbalizable representations form a global workspace in
language models.* Transformer Circuits Thread.
https://transformer-circuits.pub/2026/workspace/index.html

Block, N. (1995). On a confusion about a function of consciousness. *Behavioral
and Brain Sciences*, 18(2), 227–247.

*(Chalmers, 1995 and Dehaene et al., 2011 are already cited in the manuscript; no
new entry needed. If the organism experiment is written up separately, add a
self-citation for the ablation study here.)*

---

## Merge notes (not for the paper)

- The §6.4 block reports the *organism* experiment. If you prefer to keep the
  published CogAgent paper strictly about the reactive agent, split this into a
  short companion note and cite it, rather than folding the experiment into the
  main manuscript. Either way the numbers are reproducible from
  `../organism/` (`REPLICATION.md`, results in `../organism/results/`).
- Numbers used: hazardous profile, 100 paired seeds — intact median 178.5,
  ablated 143, Wilcoxon *z* = −6.16, *p* < 10⁻⁶, *r* ≈ 0.66; sparse profile 100/100
  ties. Update if you rerun with different profiles or seed counts.
- The mixed profile (median 237.5 vs. 148, *p* < 10⁻⁶) is available as a second
  integration-demanding world if you want two supporting conditions rather than one.
