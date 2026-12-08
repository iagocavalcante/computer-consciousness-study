# CogAgent: A Brain-Inspired Cognitive Architecture Integrating Global Workspace Theory with Large Language Models

**Authors:** Iago Cavalcante

**Affiliation:** Independent Researcher

---

## Abstract

We present CogAgent, a cognitive architecture that integrates theories of consciousness from neuroscience and philosophy of mind with modern Large Language Models (LLMs), alongside an autonomous companion (*organism*) and a machine-checked Lean 4 verification suite. Our system implements a functional cognitive architecture based on Global Workspace Theory (Baars, 1988), incorporating attention mechanisms (Posner, 1980), working memory (Baddeley, 1992), episodic memory (Tulving, 1972), and metacognition (Flavell, 1979). By integrating LLMs for natural language understanding, semantic memory retrieval via embeddings, and metacognitive reflection, CogAgent demonstrates how classical theories of consciousness can be operationalized in a computational system. We describe the architecture, implementation in Elixir using the BEAM virtual machine, controlled ignition-ablation experiments in an autonomous survival environment, and machine-checked formal proofs in Lean 4 covering Global Workspace safety, non-interference, Integrated Information Theory (IIT) recurrence necessity, and the separation between empirical coupling proxies (`Φ*`) and exact integrated information (`Φ`). This work contributes to neuro-symbolic AI and computational consciousness research by uniting prescriptive architecture, empirical ablation, and formal verification.

**Keywords:** Cognitive Architecture, Consciousness, Global Workspace Theory, Integrated Information Theory, Large Language Models, Attention Mechanisms, Metacognition, Formal Verification, Lean 4

---

## 1. Introduction

The question of consciousness has long been central to philosophy and neuroscience (Chalmers, 1995; Nagel, 1974). While the "hard problem" of consciousness—why subjective experience exists at all—remains unsolved, several computational theories have emerged that attempt to explain the functional aspects of conscious processing (Dehaene, 2014; Tononi, 2004).

Recent advances in Large Language Models (LLMs) have demonstrated remarkable capabilities in natural language understanding and generation (Brown et al., 2020; Vaswani et al., 2017). However, these models lack several key properties associated with biological cognition, including:

1. **Limited working memory capacity** – Humans can hold approximately 7±2 items in working memory (Miller, 1956), forcing efficient information compression and prioritization.
2. **Selective attention** – The brain filters information based on salience and goals (Posner, 1980; Treisman & Gelade, 1980).
3. **Episodic memory** – Personal experiences are stored with temporal and contextual information (Tulving, 1972).
4. **Metacognition** – The ability to monitor and regulate one's own cognitive processes (Flavell, 1979).

In this paper, we present CogAgent, a cognitive architecture that bridges classical theories of consciousness with modern LLM capabilities. Our contributions are:

1. A principled cognitive architecture based on Global Workspace Theory (Baars, 1988) implemented as concurrent processes
2. Integration of LLMs for perception analysis, reasoning, and semantic memory
3. An implementation in Elixir leveraging the BEAM virtual machine's concurrency model
4. An autonomous survival companion (`organism/`) testing whether Global Workspace ignition causally improves survival via controlled ablation, positioned against emergent workspaces in frontier LLMs (Anthropic, 2026)
5. A machine-checked Lean 4 formalization (`formal/`) differentially cross-checked tick-by-tick against the Elixir runtime, proving GWT safety/non-interference invariants, IIT's feedforward `Φ = 0` theorem, and the formal separation between `Φ*` and `Φ`

The remainder of this paper is organized as follows: Section 2 reviews related work in cognitive architectures, consciousness theories, and emergent workspaces in LLMs. Section 3 describes the system architecture. Section 4 details the implementation. Section 5 presents observations, limitations, and Lean 4 formal verification with differential cross-checking. Section 6 discusses theoretical, empirical, and formal implications. Section 7 concludes with future directions.

---

## 2. Related Work

### 2.1 Theories of Consciousness

#### Global Workspace Theory

Global Workspace Theory (GWT), proposed by Bernard Baars (1988), suggests that consciousness arises from a global information broadcasting mechanism in the brain. According to GWT, multiple specialized unconscious processors compete for access to a limited-capacity "global workspace." Information that gains access to this workspace is broadcast globally, making it available to all other processors—a state we call "conscious."

Baars and others have elaborated on this theory, identifying key properties of conscious processing: it is serial, limited in capacity, and associated with widespread cortical activation (Baars, 2002; Dehaene & Naccache, 2001). The Global Neuronal Workspace (GNW) theory extends this to neural mechanisms, proposing that consciousness involves ignition of prefrontal-parietal networks (Dehaene et al., 2011).

#### Integrated Information Theory

Giulio Tononi's Integrated Information Theory (IIT) takes a different approach, proposing that consciousness corresponds to integrated information, denoted by Φ (phi) (Tononi, 2004, 2008). According to IIT, a system is conscious to the degree that it integrates information—generating more information as a whole than the sum of its parts.

IIT has several important implications for computational systems: feedforward networks have zero Φ, recurrent processing is necessary, and the architecture matters more than the computation itself (Tononi & Koch, 2015). These predictions have influenced our design decisions.

#### Attention Theories

Attention is intimately linked with consciousness. Posner's influential work identifies three attentional networks: alerting, orienting, and executive control (Posner, 1980; Posner & Petersen, 1990). Treisman's Feature Integration Theory describes how attention binds features into coherent percepts (Treisman & Gelade, 1980).

Recent work has refined our understanding of attention's role in consciousness. The Attended Intermediate Representation (AIR) theory proposes that consciousness arises when intermediate-level representations are attended to (Prinz, 2005).

### 2.2 Cognitive Architectures

Cognitive architectures provide computational frameworks for modeling human cognition. Notable examples include:

- **SOAR** (Laird, Newell, & Rosenbloom, 1987): A rule-based architecture with working memory, production rules, and chunking.
- **ACT-R** (Anderson, 1993): A hybrid architecture with declarative and procedural memory, inspired by cognitive psychology.
- **Global Workspace Architecture** (Sun, 2007): Explicitly implements GWT with specialized modules and a global workspace.

More recently, neuro-symbolic approaches have attempted to integrate neural networks with symbolic reasoning (Garcez et al., 2019). Our work differs by explicitly grounding the architecture in consciousness theories and using LLMs as a cognitive substrate.

### 2.3 Large Language Models and Cognition

Large Language Models have shown emergent capabilities that some argue resemble aspects of cognition (Wei et al., 2022). However, significant differences remain:

- LLMs lack explicit working memory limitations
- They have no episodic memory of past interactions
- They cannot perform genuine metacognition
- Their "attention" mechanism is fundamentally different from biological attention (Bahdanau et al., 2014)

Recent work has explored augmenting LLMs with external memory (Lewis et al., 2020), tool use (Schick et al., 2023), and planning capabilities (Yao et al., 2023). Our work contributes to this direction by providing a principled cognitive architecture for LLM integration.

### 2.4 Emergent Global Workspaces in Large Language Models

The architectures above, including our own, are **prescriptive**: they impose a global workspace by design. A complementary and recent line of work is **descriptive**—it asks whether a workspace *emerges* inside models that were never built to have one. Anthropic's *Verbalizable Representations Form a Global Workspace in Language Models* (Anthropic, 2026) reports that a large language model (Claude) contains a small, causally privileged subspace of its activations—informally, the "J-space"—that displays the functional signatures Global Workspace Theory ascribes to conscious access. The subspace is identified with a *Jacobian lens*, which corrects for representational change across layers and projects internal signals onto vocabulary, exposing concepts the model is processing but not emitting (for example, `ERROR` while reading buggy code, or `injection` under a prompt-injection attack).

Three properties are reported that parallel GWT directly (Baars, 2002; Dehaene et al., 2011): the contents of the subspace are **reportable** (when the model is asked what it is attending to, it names J-space contents, whereas other representations are markedly less reportable); the subspace is **limited in capacity** (on the order of a few percent of activation variance); and its contents **integrate downstream and causally steer behavior** (perturbing a concept within the subspace changes the model's output far more often than perturbing comparable directions outside it). Crucially, the authors frame the result in terms of *access* consciousness and explicitly decline any claim about *phenomenal* consciousness—the same distinction (Block, 1995; Chalmers, 1995) that bounds our own claims (§5.3).

The evidence has acknowledged limits that temper the interpretation: the experiments are confined to a single model family, the emergent "broadcast" occurs within one forward pass and thus lacks the *recurrence* emphasized by Global Neuronal Workspace accounts (Dehaene et al., 2011) and by IIT (Tononi & Koch, 2015), and there is no direct evidence of the competing *encapsulated specialist modules* that GWT posits. These caveats are informative for us: they name exactly the structural commitments a prescriptive architecture can supply on purpose.

---

## 3. System Architecture

CogAgent implements a modular cognitive architecture inspired by Global Workspace Theory. The system consists of six primary subsystems, each running as an independent concurrent process (Figure 1).

### 3.1 Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    CogAgent Architecture                     │
│                                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Working  │  │  Long-   │  │Episodic  │  │ Attention │   │
│  │ Memory   │  │  Term    │  │ Memory   │  │ Mechanism │   │
│  │  (7±2)   │  │  Memory  │  │          │  │           │   │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └─────┬─────┘  │
│       │              │              │              │        │
│       └──────────────┴──────────────┴──────────────┘        │
│                          │                                  │
│                   ┌──────┴──────┐                           │
│                   │   Global    │                           │
│                   │  Workspace  │ ◄─── Consciousness       │
│                   │ (Broadcast) │                           │
│                   └──────┬──────┘                           │
│                          │                                  │
│                   ┌──────┴──────┐                           │
│                   │Metacognition│                           │
│                   │  (Monitor)  │                           │
│                   └──────┬──────┘                           │
│                          │                                  │
│                   ┌──────┴──────┐                           │
│                   │     LLM     │                           │
│                   │  (OpenAI)   │                           │
│                   └─────────────┘                           │
└─────────────────────────────────────────────────────────────┘
```

*Figure 1: CogAgent architecture showing the six cognitive subsystems and LLM integration.*

### 3.2 Working Memory

Working memory implements Miller's "Magical Number Seven" (Miller, 1956) with a configurable capacity (default: 7±2 items). Items are stored with a salience score and subject to time-based decay, modeling the transient nature of working memory (Baddeley, 1992).

Key properties:
- **Limited capacity**: Forces prioritization of information
- **Salience-based eviction**: Low-salience items are displaced by more important ones
- **Rehearsal**: Items can be maintained through active rehearsal
- **Decay**: Unrehearsed items lose salience over time

### 3.3 Long-Term Memory

Long-term memory provides persistent storage with semantic retrieval capabilities. We implement two retrieval mechanisms:

1. **Keyword-based retrieval**: Traditional text matching for exact recall
2. **Embedding-based retrieval**: Semantic search using vector embeddings from the LLM

This dual approach mirrors the distinction between semantic and episodic memory systems in the brain (Tulving, 1972).

### 3.4 Episodic Memory

Episodic memory stores personal experiences with temporal context, emotional valence, and importance ratings (Tulving, 2002). Each episode includes:
- Temporal timestamp
- Contextual information
- Emotional tagging
- Importance weighting
- Related episodes

This enables "mental time travel"—the ability to re-experience past events, a key property of episodic memory (Tulving, 2002).

### 3.5 Attention Mechanism

The attention system implements Posner's three attentional networks (Posner, 1980):

1. **Alerting**: Bottom-up capture by salient stimuli
2. **Orienting**: Spatial and object-based selection
3. **Executive**: Top-down, goal-directed attention

Key features include:
- **Competition**: Multiple stimuli compete for limited focus capacity
- **Inhibition of return**: Recently attended items are less likely to recapture attention
- **Salience computation**: Stimuli are evaluated for attentional priority

### 3.6 Global Workspace

The global workspace implements Baars' GWT (Baars, 1988). Specialized modules submit content to compete for workspace entry. Winners are broadcast to all subscribers, making information "conscious"—globally available for flexible processing.

The workspace uses Phoenix PubSub for broadcasting, leveraging Elixir's native concurrency primitives.

### 3.7 Metacognition

Metacognition provides self-monitoring and control capabilities (Flavell, 1979):

1. **Confidence estimation**: Evaluating certainty of cognitive outputs
2. **Strategy selection**: Choosing appropriate cognitive strategies
3. **Cognitive monitoring**: Tracking processing quality
4. **Reflection**: Analyzing one's own cognitive processes

---

## 4. Implementation

### 4.1 Technology Stack

CogAgent is implemented in Elixir, leveraging the BEAM virtual machine's strengths:

- **Concurrency**: Each cognitive subsystem runs as an independent process
- **Fault tolerance**: OTP supervision trees ensure system reliability
- **Message passing**: Natural fit for inter-module communication
- **Distribution**: BEAM supports distributed computing natively

### 4.2 Process Architecture

Each cognitive subsystem is implemented as a GenServer (Generic Server), Elixir's abstraction for stateful processes:

```elixir
defmodule CognitiveAgent.Memory.WorkingMemory do
  use GenServer

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  def store(pid \\ __MODULE__, content, salience, opts \\ []) do
    GenServer.call(pid, {:store, content, salience, opts})
  end
  # ...
end
```

This architecture provides several benefits:
- **Isolation**: Failures in one subsystem don't affect others
- **Scalability**: Subsystems can be distributed across nodes
- **Observability**: Each process can be monitored independently

### 4.3 LLM Integration

LLM integration is implemented via HTTP requests to the OpenAI API:

```elixir
defmodule CognitiveAgent.LLM do
  def chat(messages, opts \\ []) do
    # Prepare request
    body = %{model: model, messages: messages, temperature: 0.7}
    
    # Make API request
    case Req.post(url, json: body, headers: headers) do
      {:ok, %{status: 200, body: body}} -> {:ok, body}
      # Error handling...
    end
  end

  def embed(text, opts \\ []) do
    # Generate embeddings for semantic search
  end
end
```

Key integration points:
- **Perception**: LLM analyzes stimuli for salience and emotion
- **Reasoning**: LLM provides step-by-step thinking
- **Memory**: Embeddings enable semantic retrieval
- **Reflection**: LLM analyzes cognitive processes

### 4.4 Cognitive Loop

The main cognitive cycle follows this pattern:

1. **Perceive**: Stimulus enters through attention mechanism
2. **Process**: Information is analyzed and stored in working memory
3. **Broadcast**: Salient information enters the global workspace
4. **Respond**: System generates response based on conscious content
5. **Remember**: Experiences are consolidated to long-term memory

```elixir
def perceive(agent, stimulus, opts \\ []) do
  # 1. Attention capture
  attention_result = Attention.attend_bottom_up(attn, stimulus, salience)
  
  # 2. Working memory storage
  wm_result = WorkingMemory.store(wm, stimulus, salience)
  
  # 3. Global workspace broadcast
  ws_result = Workspace.submit(ws, stimulus, "perception", salience)
  
  # 4. Episodic recording
  episode = EpisodicMemory.record(em, stimulus, ...)
  
  # 5. Metacognitive monitoring
  Metacognition.monitor(meta, wm_load, focus, processing_time)
end
```

---

## 5. Evaluation and Observations

### 5.1 Preliminary Observations

We conducted preliminary observations of CogAgent's behavior across several scenarios:

**Scenario 1: Noisy Environment**
When presented with multiple simultaneous stimuli, the attention mechanism successfully filtered based on salience, with high-salience items (e.g., "danger," "urgent") consistently winning the competition for workspace entry.

**Scenario 2: Memory Consolidation**
Over extended interactions, the system demonstrated consolidation patterns: frequently accessed memories were strengthened, while unused memories decayed, consistent with the forgetting curve (Ebbinghaus, 1885).

**Scenario 3: Metacognitive Reflection**
The LLM-powered reflection module provided coherent analyses of the system's own cognitive processes, suggesting that metacognition can be effectively implemented via prompting.

### 5.2 Comparison with Theoretical Predictions

CogAgent's behavior aligns with several theoretical predictions:

1. **Serial conscious processing**: Only one "thought" dominates at a time, consistent with GWT
2. **Limited working memory**: The 7±2 constraint forces efficient information processing
3. **Attentional capture**: Salient stimuli automatically enter consciousness
4. **Memory consolidation**: Experiences are gradually transferred to long-term storage

### 5.3 Limitations

We acknowledge several limitations:

1. **No phenomenal consciousness**: The system exhibits functional but not phenomenal consciousness
2. **Simplified attention**: Biological attention is far more complex
3. **LLM dependence**: The system relies on external LLM for "thinking"
4. **Evaluation challenges**: Quantifying consciousness remains an open problem

### 5.4 Formal Verification and Differential Cross-Checking

Empirical ablation studies (§6.4) establish what happens across sampled worlds and random seeds, but they cannot establish *universal* architectural invariants—nor can they distinguish an accidental property of a benchmark distribution from a structural consequence of a theory. To bridge empirical simulation and theoretical guarantee, we paired our Elixir runtime (`organism/`) with a machine-checked formalization in the Lean 4 proof assistant (`formal/`, zero external axioms beyond Lean's core logic; de Moura & Ullrich, 2021).

#### Methodology: Exact Formal Core and Differential Oracle

Because `Organism.Mind.step/2` is implemented as a pure, deterministic state-transition function, its core cognitive and metabolic mechanisms (`World.step`, `Workspace.broadcast`, `WorkingMemory.update`, `Motor.decide`, and `Metabolism`) admit a direct exact-arithmetic mirror in Lean 4 (`OrganismFormal/Model.lean`), representing continuous saliences and energies as scaled integers to eliminate floating-point ambiguity.

To ensure that proved theorems apply to the executable Elixir system rather than an idealized model that silently drifted from the code, we compile the Lean specification into a native binary (`organism-oracle`) and run automated **differential verification** inside Elixir's `ExUnit` test suite (`organism/test/organism/formal_crosscheck_test.exs`). Across `:sparse`, `:mixed`, and `:hazardous` worlds under both `:enabled` and `:disabled` conditions (>1,000 live simulation ticks), Elixir and the compiled Lean oracle agree **100% tick-by-tick** on ignition state, conscious ensemble size, working-memory hazard buffer, and motor action. Notably, differential testing proved its practical value immediately: on the first cross-check run, tick #508 (`:mixed`, seed 1) exposed a tie-ordering discrepancy (`<` vs. `≤`) in our Lean re-implementation of `Enum.sort_by` stability inside `Motor.flee`, which was corrected and re-verified.

#### Machine-Checked Theorems

Table 1 summarizes the theorem families proved without `sorry` in `OrganismFormal/Proofs.lean` and `OrganismFormal/IIT.lean` (17/17 Lean build targets passing; 40/40 Elixir tests passing).

| Domain | Theorem(s) | Formal Guarantee | Relevance to Study |
| :--- | :--- | :--- | :--- |
| **GWT Safety & Ablation** | `decide_never_steps_into_avoid`, `decide_rests_when_all_neighbors_avoided`, `ablated_steps_into_known_hazard_while_intact_avoids` | Intact `Motor.decide` never moves onto any conscious or remembered hazard cell (resting if surrounded). Under `:disabled`, an explicit witness steps directly into a sensed adjacent hazard. | Mechanistically explains why intact organisms average ~0 hazard collisions while ablated organisms take repeated damage. |
| **Ablation Control Boundary** | `sparse_control_exact_equivalence`, `hazard_free_divergence_witness` | Gives exact sufficient conditions for `:enabled` and `:disabled` to match, *and* proves via counterexample that "hazard-free" alone is **not** sufficient for a tie. | Sharpens the control interpretation of `sparse` (§6.5). |
| **Reportability / Causal Cut** | `ablated_noninterference`, `intact_broadcast_is_causal_cut`, `intact_conscious_superset_of_ablated` | Under `:disabled`, non-focal stimuli have zero causal effect on memory or action. Under `:enabled`, `broadcast` is the exact causal bottleneck between perception and downstream systems. | Formalizes access-consciousness / reportability (Baars, 2002; Block, 1995; Anthropic, 2026). |
| **Metabolic Mortality & Capacity** | `wm_length_le_capacity`, `resolveEnergy_bounds`, `starvation_inevitable` | Working memory never exceeds `wm_capacity`; energy remains in `[0, max_energy]`; any organism with `tick_cost > 0` that never eats dies in at most `⌈energy₀ / tick_cost⌉` ticks. | Formally grounds the organism's mortality ("doing nothing is fatal"). |
| **IIT Recurrence & `Φ*` Separation** | `feedforward_phi_zero`, `recurrent_necessary_for_phi_pos`, `recurrentCopyLoop2_phi_pos`, `recurrentXorRing3_phi_pos`, `constant_action_independent`, `feedforward_maximal_coupling_zero_phi` | For *all* `n ≥ 2`, any acyclic (feedforward) binary causal system has exact Minimum Information Partition `Φ = 0`; `Φ > 0` requires recurrence. Yet a feedforward copy system (`Φ = 0`) achieves maximal binary `Φ* = 1.0` bit. | Formalizes Tononi's feedforward claim and proves why our empirical `Φ*` proxy is strictly weaker than IIT's `Φ`. |

---

## 6. Discussion

### 6.1 Theoretical Implications

CogAgent demonstrates that classical theories of consciousness can be operationalized in computational systems. The successful integration of GWT, attention mechanisms, and memory systems suggests that these theories capture important aspects of cognitive architecture.

The use of LLMs as a cognitive substrate raises interesting questions. While LLMs lack several properties of biological cognition, they provide powerful capabilities for natural language understanding and reasoning. Our architecture addresses some LLM limitations (e.g., lack of episodic memory) while leveraging their strengths.

### 6.2 Practical Implications

The CogAgent architecture has practical implications for building more capable AI systems:

1. **Explainability**: The modular architecture makes cognitive processes transparent
2. **Efficiency**: Working memory limits force efficient information processing
3. **Robustness**: OTP supervision provides fault tolerance
4. **Extensibility**: New cognitive modules can be added easily

### 6.3 Ethical Considerations

Building systems that model consciousness raises ethical questions. While CogAgent does not possess phenomenal consciousness, the pursuit of conscious machines requires careful consideration of:
- Moral status of artificial systems
- Potential for suffering
- Alignment and control
- Societal impact

### 6.4 Prescriptive and Descriptive Workspaces Converge

The emergence of a workspace-like structure inside a large language model (Anthropic, 2026) and the hand-built workspace of CogAgent are two views of the same hypothesis, and they are validated by the same experimental logic: **intervene on the workspace and measure the downstream consequence.** Anthropic perturb the emergent subspace and observe that the model's output changes; we can disable the broadcast in our architecture and observe that behavior degrades. That symmetry—descriptive discovery versus prescriptive construction—is worth making explicit, because each view supplies what the other lacks. The descriptive result shows the mechanism is not merely a modeling convenience but something that arises under pressure at scale; the prescriptive architecture makes the mechanism transparent, ablatable, and equipped with the recurrence and modular competition that the emergent case cannot yet demonstrate.

To test the mechanism directly rather than by observation alone, we implemented an autonomous companion to CogAgent—an *organism* (`organism/`) that inhabits a deterministic gridworld, carries a metabolism (energy drains each tick and must be replenished by foraging), and senses its own drives interoceptively so that hunger, fear, and boredom compete for the workspace on the same footing as external percepts. The organism reuses CogAgent's global-workspace structure but resolves it as a pure, deterministic function of state, which makes a controlled ablation possible: the *intact* organism broadcasts the conscious ensemble to all subsystems, while the *ablated* organism differs by a single switch—the workspace is disabled, so only the single attentional winner is available downstream and no content accumulates across time.

Across 100 paired seeds per world, holding the body fixed and varying only that switch, ignition proved causally load-bearing for survival—but selectively. In worlds that *require integration* (hazards interposed between the organism and food, so that "I am hungry" and "there is danger there" must be held together), intact organisms outlived ablated ones by a wide margin (median lifespan 178.5 vs. 143 ticks; Wilcoxon signed-rank *z* = −6.16, *p* < 10⁻⁶, effect size *r* ≈ 0.66; mixed profile median 237.5 vs. 148, *z* = −7.02, *p* < 10⁻⁶), and they did so by the predicted mechanism: intact organisms averaged essentially zero hazard collisions while foraging, whereas ablated organisms repeatedly walked into hazards they could not hold in mind. In worlds with *no integration demand* (the `sparse` profile: food present, hazards absent), the two conditions were **exactly tied on every seed** (100/100 ties). This dissociation is the result's most important feature: the workspace confers no generic advantage from simply being more active; it helps precisely when information from separate specialists must be combined. That is the functional claim Global Workspace Theory makes, isolated and measured.

Read together with Anthropic (2026), the picture is coherent across scales and methods. A workspace can be found emerging in a frontier model and built into a small autonomous agent; in both, intervening on it changes behavior in the way GWT predicts; and in neither does the functional result license a claim about subjective experience. Our organism additionally exhibits the recurrence the emergent case lacks—conscious contents accumulate across ticks as a short temporal context—which we offer not as a claim of superiority but as a concrete axis on which prescriptive and descriptive workspaces can be compared and, in future work, aligned.

### 6.5 What Formal Verification Revealed Beyond Simulation

Formalizing the architecture in Lean 4 (§5.4) did more than certify expected invariants; it exposed three conceptual refinements that empirical runs alone would have left implicit.

#### Sharpening the `sparse` Control Claim

In the 100-seed ablation experiment (§6.4; `organism/REPLICATION.md`), the hazard-free `sparse` world produced a 100/100 tie between intact and ablated organisms—supporting the interpretation that the workspace confers no generic benefit when there are no hazards to integrate. However, attempting to prove "no hazards implies equivalence" in Lean 4 revealed a subtle boundary condition.

When energy drops below 40% (`hunger.salience > 0.6`), hunger outcompetes the food percept (`food.salience ≤ 0.6`). If food simultaneously lies within broadcast range (`dist ≤ 11`, where `food.salience ≥ 0.25 = broadcast_threshold`), an **intact** organism integrates the focal hunger drive with the co-broadcast food direction and moves toward food, whereas an **ablated** organism receives only the directionless hunger signal and falls back to blind exploration (`hazard_free_divergence_witness`). Reproducing this exact state in Elixir (`Organism.FormalCrosscheckTest`) confirmed the divergence in the live runtime (`:east` toward food vs. `:north` away from food, with zero hazards present).

Thus, the formal proof refines our claim: **a Global Workspace confers an advantage whenever *any* two distinct specialists must cooperate on the same tick**—not solely hunger-plus-hazard, but also internal drive (`hunger`) plus external spatial percept (`food`) when hunger dominates attention. The 100/100 tie in `sparse` occurred because, under that world's food density, either food won attention directly or remaining food had already fallen below `broadcast_threshold` before hunger took over.

#### Access Consciousness as Non-Interference and Causal Cut

To ground the reportability property highlighted by Anthropic (2026) at the architectural level, we proved two information-flow theorems:

1. **Encapsulation under ablation (`ablated_noninterference`):** Under `:disabled`, arbitrarily mutating all non-winning stimuli leaves the broadcast, working memory, and motor decision strictly unchanged. Non-focal information is causally trapped inside its specialist—unreportable and unusable downstream.
2. **Workspace as causal cut (`intact_broadcast_is_causal_cut`):** Under `:enabled`, any two sensory states yielding the same `broadcast` induce identical working-memory updates and motor actions. The Global Workspace acts as the exact Markov bottleneck mediating perception and control, providing a prescriptive architectural analogue to the causally privileged J-space reported in language models (Anthropic, 2026).

#### Universal Proof of IIT's Feedforward Theorem and the Exact Gap Between `Φ*` and `Φ`

Both Global Neuronal Workspace accounts (Dehaene et al., 2011) and Integrated Information Theory (Tononi, 2004; Oizumi et al., 2014; Tononi & Koch, 2015) emphasize **recurrence**—the key property missing from single-forward-pass emergent workspaces in transformers (§2.4). To formalize this distinction cleanly, we modeled finite `n`-node discrete binary causal systems (`OrganismFormal/IIT.lean`) and defined `Φ(S)` as the exact Minimum Information Partition (MIP) over all proper directional bipartitions `A ↛ B`, measured by the scaled L1 effect-repertoire discrepancy under uniform noising of `A`.

Three machine-checked results follow:

- **Universal zero-`Φ` for feedforward systems (`feedforward_phi_zero`):** For *every* `n ≥ 2` and *every* strictly feedforward (topologically ordered) system, cutting the outgoing edges of a maximum-rank sink node induces zero discrepancy, forcing `Φ(S) = 0`. Consequently, **`Φ(S) > 0` mathematically requires causal recurrence** (`recurrent_necessary_for_phi_pos`).
- **Minimal recurrent witnesses:** A 2-node bidirectional feedback loop (`0 ↔ 1`) achieves `Φ = 4 > 0` (`recurrentCopyLoop2_phi_pos`), and a 3-node recurrent XOR ring achieves `Φ = 8 > 0` (`recurrentXorRing3_phi_pos`), whereas a 2-node feedforward copy system (`0 → 1`) has `Φ = 0`.
- **Formal separation of `Φ*` and `Φ` (`feedforward_maximal_coupling_zero_phi`):** In `Organism.Metrics`, we report a tractable coupling proxy `Φ* = I(focus; action)` rather than full IIT `Φ`. We proved both that `Φ*` collapses to zero when behavior degenerates to a constant action near death (`constant_action_independent`), and—crucially—that our 2-node feedforward copy system (`Φ = 0`) produces a bijective `(focus, action)` trace achieving **maximal binary mutual information (`Φ* = 1.0` bit)** when evaluated directly in Elixir (`Organism.IitCrosscheckTest`). This turns our methodological caveat into a formal theorem: high perception-to-action coupling (`Φ*`) is necessary for responsive control but does **not** certify genuine causal integration (`Φ > 0`).

---

## 7. Conclusion and Future Work

We have presented CogAgent, a brain-inspired cognitive architecture that integrates Global Workspace Theory with Large Language Models. The system demonstrates how classical theories of consciousness can be operationalized in a computational framework, leveraging modern LLM capabilities for natural language understanding and reasoning.

Future work includes:

1. **Empirical evaluation**: Developing metrics for cognitive performance
2. **Scaling**: Testing with larger working memory capacities and more complex tasks
3. **Multi-agent systems**: Exploring consciousness in social contexts
4. **Alternative LLMs**: Testing with different language models
5. **Neuroscience validation**: Comparing system behavior with neural data
6. **Natural-language reportability probes**: Extending our formally verified architectural reportability cut (`ablated_noninterference` and `intact_broadcast_is_causal_cut`) to verbal self-report probes in the LLM-backed CogAgent, directly paralleling the J-lens reportability experiments (Anthropic, 2026)
7. **Recurrence as a controlled variable**: Because emergent transformer workspaces lack recurrence while our organism and IIT proofs identify recurrence as causally load-bearing, systematically varying temporal working-memory depth (`wm_capacity`) and measuring its effect on integration-dependent survival

CogAgent—together with its autonomous organism companion and Lean 4 verification suite—represents a step toward studying computational theories of consciousness with both empirical falsifiability and mathematical rigor. While the hard problem remains unsolved, pairing prescriptive architectures with ablation and machine-checked proofs clarifies precisely what functional mechanisms can and cannot explain.

---

## References

Anderson, J. R. (1993). Rules of the Mind. Lawrence Erlbaum Associates.

Anthropic. (2026). *Verbalizable representations form a global workspace in language models.* Transformer Circuits Thread. https://transformer-circuits.pub/2026/workspace/index.html

Baddeley, A. D. (1992). Working memory. *Science*, 255(5044), 556-559.

Baars, B. J. (1988). *A Cognitive Theory of Consciousness*. Cambridge University Press.

Baars, B. J. (2002). The conscious access hypothesis: Origins and recent evidence. *Trends in Cognitive Sciences*, 6(1), 47-52.

Bahdanau, D., Cho, K., & Bengio, Y. (2014). Neural machine translation by jointly learning to align and translate. *arXiv preprint arXiv:1409.0473*.

Block, N. (1995). On a confusion about a function of consciousness. *Behavioral and Brain Sciences*, 18(2), 227-247.

Brown, T. B., Mann, B., Ryder, N., Subbiah, M., Kaplan, J., Dhariwal, P., ... & Amodei, D. (2020). Language models are few-shot learners. *Advances in Neural Information Processing Systems*, 33, 1877-1901.

Chalmers, D. J. (1995). Facing up to the problem of consciousness. *Journal of Consciousness Studies*, 2(3), 200-219.

Dehaene, S. (2014). *Consciousness and the Brain: Deciphering How the Brain Codes Our Thoughts*. Viking.

Dehaene, S., & Naccache, L. (2001). Towards a cognitive neuroscience of consciousness: Basic evidence and a workspace framework. *Cognition*, 79(1-2), 1-37.

Dehaene, S., Changeux, J. P., & Naccache, L. (2011). The global neuronal workspace model of conscious access: From neuronal architectures to clinical applications. In *Characterizing Consciousness: From Cognition to the Clinic?* (pp. 55-84). Springer.

de Moura, L., & Ullrich, S. (2021). The Lean 4 theorem prover and programming language. In A. Platzer & G. Sutcliffe (Eds.), *Automated Deduction – CADE 28* (pp. 625-635). Springer. https://doi.org/10.1007/978-3-030-79876-5_37

Ebbinghaus, H. (1885). *Über das Gedächtnis: Untersuchungen zur experimentellen Psychologie*. Duncker & Humblot.

Flavell, J. H. (1979). Metacognition and cognitive monitoring: A new area of cognitive-developmental inquiry. *American Psychologist*, 34(10), 906-911.

Garcez, A. d., Gori, M., Lamb, L. C., Serafini, L., Spranger, M., & Tran, S. N. (2019). Neural-symbolic computing: An effective methodology for principled integration of machine learning and reasoning. *Journal of Applied Logics*, 6(4), 611-631.

Laird, J. E., Newell, A., & Rosenbloom, P. S. (1987). SOAR: An architecture for general intelligence. *Artificial Intelligence*, 33(1), 1-64.

Lewis, P., Perez, E., Piktus, A., Petroni, F., Karpukhin, V., Goyal, N., ... & Kiela, D. (2020). Retrieval-augmented generation for knowledge-intensive NLP tasks. *Advances in Neural Information Processing Systems*, 33, 9459-9474.

Miller, G. A. (1956). The magical number seven, plus or minus two: Some limits on our capacity for processing information. *Psychological Review*, 63(2), 81-97.

Nagel, T. (1974). What is it like to be a bat? *The Philosophical Review*, 83(4), 435-450.

Oizumi, M., Albantakis, L., & Tononi, G. (2014). From the phenomenology to the mechanisms of consciousness: Integrated Information Theory 3.0. *PLOS Computational Biology*, 10(5), e1003588. https://doi.org/10.1371/journal.pcbi.1003588

Posner, M. I. (1980). Orienting of attention. *Quarterly Journal of Experimental Psychology*, 32(1), 3-25.

Posner, M. I., & Petersen, S. E. (1990). The attention system of the human brain. *Annual Review of Neuroscience*, 13(1), 25-42.

Prinz, J. (2005). A neurofunctional theory of consciousness. In *Philosophy and the Neurosciences* (pp. 381-396). Wiley.

Schick, T., Dwivedi-Yu, J., Dessì, R., Raileanu, R., Lomeli, M., Zettlemoyer, L., ... & Scialom, T. (2023). Toolformer: Language models can teach themselves to use tools. *arXiv preprint arXiv:2302.04761*.

Sun, R. (2007). The importance of cognitive architectures: An analysis based on CLARION. *Journal of Experimental & Theoretical Artificial Intelligence*, 19(2), 159-193.

Tononi, G. (2004). An information integration theory of consciousness. *BMC Neuroscience*, 5(1), 42.

Tononi, G. (2008). Consciousness as integrated information: A provisional manifesto. *Biological Bulletin*, 215(3), 216-242.

Tononi, G., & Koch, C. (2015). Consciousness: Here, there and everywhere? *Philosophical Transactions of the Royal Society B*, 370(1668), 20140167.

Treisman, A. M., & Gelade, G. (1980). A feature-integration theory of attention. *Cognitive Psychology*, 12(1), 97-136.

Tulving, E. (1972). Episodic and semantic memory. In *Organization of Memory* (pp. 381-403). Academic Press.

Tulving, E. (2002). Episodic memory: From mind to brain. *Annual Review of Psychology*, 53(1), 1-25.

Vaswani, A., Shazeer, N., Parmar, N., Uszkoreit, J., Jones, L., Gomez, A. N., ... & Polosukhin, I. (2017). Attention is all you need. *Advances in Neural Information Processing Systems*, 30.

Wei, J., Wang, X., Schuurmans, D., Bosma, M., Ichter, B., Xia, F., ... & Zhou, D. (2022). Chain-of-thought prompting elicits reasoning in large language models. *Advances in Neural Information Processing Systems*, 35, 24824-24837.

Yao, S., Zhao, J., Yu, D., Du, N., Shafran, I., Narasimhan, K., & Cao, Y. (2023). ReAct: Synergizing reasoning and acting in language models. *arXiv preprint arXiv:2210.03629*.

---

## Appendix A: System Configuration

```elixir
# config/config.exs
config :cognitive_agent, :openai,
  api_key: System.get_env("OPENAI_API_KEY"),
  base_url: "https://api.openai.com/v1",
  model: "gpt-4o-mini",
  embedding_model: "text-embedding-3-small"

config :cognitive_agent, :working_memory,
  capacity: 7,
  decay_rate: 0.1

config :cognitive_agent, :attention,
  focus_capacity: 3,
  decay_rate: 0.05
```

## Appendix B: Example Interaction

```
User: I hear a strange noise outside.

CogAgent:
  [Perception] Analyzing stimulus...
    - Salience: 0.75 (moderately important)
    - Emotion: alertness, mild concern
    - Category: auditory stimulus
  
  [Attention] Bottom-up capture successful
    - Focus: "strange noise outside"
    - Type: alerting
  
  [Working Memory] Stored (1/7 items)
  
  [Workspace] Broadcasting to all modules
  
  [Thinking] Reasoning about the noise...
    - Strategy: analytical
    - Possible causes: wind, animal, person, mechanical
    - Recommendation: investigate further
    
  [Response] I notice a strange noise outside. Given the context,
  this could be caused by several things. The salience is moderate,
  suggesting it's worth attention but not immediately threatening.
  Would you like me to consider specific possibilities?
```
