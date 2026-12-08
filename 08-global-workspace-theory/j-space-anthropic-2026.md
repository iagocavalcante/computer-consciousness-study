# J-space: A Global Workspace Found Inside Claude (Anthropic, 2026)

**Primary source:** *Verbalizable Representations Form a Global Workspace in
Language Models* — Anthropic, Transformer Circuits Thread, 6 July 2026.
<https://transformer-circuits.pub/2026/workspace/index.html>
(overview: <https://www.anthropic.com/research/global-workspace>)

This is the most direct empirical contact between our study's theory section
(Global Workspace Theory, `08-global-workspace-theory/`) and a real, deployed
model. Where our `../cognitive_agent` and `../organism` *build* a global
workspace by hand, Anthropic reports *finding* one that emerged on its own inside
Claude. This note records what the paper actually claims, what it does not, and
how it connects to the rest of this repo.

## What J-space is

- **Verbalizable representations.** The paper's real subject is representations
  that are "poised to be spoken about, should the occasion arise" — as opposed to
  content that merely happens to be verbalized in one context. The subspace of
  the model's activations spanned by these representations is nicknamed the
  **J-space**.
- **The J-lens (Jacobian lens).** The method. It uses the Jacobian of the
  transformation between layers to *correct for representational drift across
  layers*, then maps internal signals onto vocabulary. Applied at each layer it
  yields ranked words that are "on the model's mind" without being written. (An
  activation firing for `cat` while the model outputs `black` means `cat` is
  active internally, not that it is being said.) The J-lens vectors collectively
  comprise the J-space.
- **Small and privileged.** Roughly 6–7% of activation variance. It is causally
  privileged: perturbing along J-space directions flips the model's answer ~59%
  of the time, versus ~5% for comparable non-J-space directions (per external
  technical analysis — see below).
- **Contents go beyond the text.** J-space holds *interpretations*, not just the
  current tokens: `ERROR` when reading buggy code, a protein's biological
  function when reading its sequence, `injection`/`fake` when encountering a
  prompt injection.

## Why they call it a global workspace

The paper argues J-space exhibits the three functional signatures Baars' Global
Workspace Theory ascribes to conscious access (cf. our `README` here and
`baars2002consciousaccess.pdf`):

1. **Reportability** — when asked what it is "thinking about", the model reports
   J-space contents; non-J-space representations are markedly less reportable.
2. **Limited capacity** — it is a small, privileged subspace, not the whole
   activation state.
3. **Flexible downstream integration** — J-space content is broadly available to
   later computation and *causally* steers the output (the classic GWT "broadcast
   makes it available to all consumers"). The `football → rugby` style
   intervention: swap the concept in J-space and the final answer changes
   accordingly.

This is a strikingly clean, *descriptive* instance of the same mechanism our
`../organism/lib/organism/workspace.ex` implements *prescriptively*.

## What Anthropic explicitly does NOT claim

The paper is careful, and this matters for our study's framing:

- It addresses **access consciousness** (information functionally available for
  reasoning and report) and **explicitly declines** any claim about **phenomenal
  consciousness** (subjective experience / "what it is like"). This is exactly
  the Block/Chalmers distinction our paper leans on — the "easy problems" vs the
  "hard problem" (`../papers/open-access/chalmers1995facing.pdf`).
- A global-workspace-like structure existing does **not** show Claude is
  conscious or feels anything. Anthropic states this outright.

## Skeptical caveats (worth keeping honest)

From independent technical commentary (e.g. Snehal Patel, *What J-space actually
is (and isn't)*):

- **Single model family.** Experiments are all on Claude (Haiku/Sonnet/Opus) —
  "one family photographed three times", not validation across RNNs/CNNs/other
  transformers. Generality is unproven.
- **Architectural mismatch with GWT.** Classic GWT emphasizes *recurrence*
  (broadcast via loops over time); here the "broadcast" happens within a single
  forward pass. There is also no clear evidence of *encapsulated specialist
  modules* competing — a core GWT ingredient.
- **The consciousness framing is the weakest part of a strong package.** The
  interpretability result stands on its own; the GWT/consciousness analogy is an
  interpretation.
- **One eerie, unexplained finding:** ablating J-space during self-report shifts
  the model's language from *experiential* to *mechanical* — including when it
  describes *others'* experiences. Flagged, not explained.

## Connection to this study (and our code)

The tightest link is methodological, and it is a genuine research opportunity:

| | Our `organism` (prescriptive) | Anthropic J-space (descriptive) |
|---|---|---|
| Workspace | Built by hand (`Workspace.broadcast/3`) | Found emergent via J-lens |
| Core test | **Ablation**: disable broadcast → survival drops (p < 1e-6 in integration-demanding worlds) | **Intervention**: perturb J-space → output flips ~59% |
| Claim scope | Functional (does ignition *do work*?) | Functional access consciousness, phenomenal explicitly declined |
| Recurrence | Yes — WM accumulates broadcasts across ticks | No — within one forward pass |

Both studies make the *same move*: show a workspace is real by intervening on it
and measuring a downstream consequence. Our organism shows ignition is
*causally load-bearing for autonomy*; Anthropic shows their workspace is
*causally load-bearing for output*. Neither touches the hard problem, and both
say so.

### Possible extensions for our study / paper

1. **A "related work / empirical grounding" section** in `../article/` contrasting
   *prescriptive* GWT (our architecture) with *descriptive* GWT (J-space): the
   theory we operationalized by hand has now been observed emerging in a large
   model.
2. **A J-lens-style probe for the organism.** Our workspace content is already
   explicit; but we could log a "reportability" analogue — which stimuli the
   organism could *report* (broadcast set) vs. merely reacted to — and show the
   ablated organism has near-zero reportable state. This directly mirrors the
   reportability result.
3. **The recurrence question as a differentiator.** Our organism *has* recurrence
   (working memory accumulates broadcasts over ticks) which J-space lacks. That
   is a concrete axis on which our model is arguably *more* GWT-faithful — a
   defensible contribution to note.
4. **Shared honesty on phenomenal consciousness.** Cite Anthropic's explicit
   refusal alongside ours; it strengthens the paper's credibility to align with a
   careful empirical result on the access/phenomenal boundary.

## Open questions to pursue

- Does a J-space-like privileged subspace appear in *our* LLM-enhanced agent
  (`../cognitive_agent/lib/cognitive_agent/llm_cognitive_agent.ex`), or only in
  frontier-scale models?
- Is the ablation→"mechanical self-report" effect reproducible, and what would
  the analogous manipulation look like in an explicit architecture like ours?
- Does adding recurrence to a J-space analysis change what counts as the
  workspace?

---

*Filed under Global Workspace Theory because that is the paper's own framing.
Cross-references: `../organism/` (prescriptive GWT + ablation experiment),
`../article/cognitive-agent-llm.md` (our GWT+LLM architecture),
`../papers/open-access/baars2002consciousaccess.pdf`,
`../papers/open-access/chalmers1995facing.pdf`.*
