# CogAgent: A Brain-Inspired Cognitive Architecture Integrating Global Workspace Theory with Large Language Models

**Authors:** Iago Cavalcante

**Affiliation:** Independent Researcher

---

## Abstract

We present CogAgent, a novel cognitive architecture that integrates theories of consciousness from neuroscience and philosophy of mind with modern Large Language Models (LLMs). Our system implements a functional cognitive architecture based on Global Workspace Theory (Baars, 1988), incorporating attention mechanisms (Posner, 1980), working memory (Baddeley, 1992), episodic memory (Tulving, 1972), and metacognition (Flavell, 1979). By integrating LLMs for natural language understanding, semantic memory retrieval via embeddings, and metacognitive reflection, CogAgent demonstrates how classical theories of consciousness can be operationalized in a computational system. We describe the architecture, implementation in Elixir using the BEAM virtual machine, and present preliminary observations on the system's behavior. This work contributes to the growing field of neuro-symbolic AI by providing a principled approach to building cognitive agents grounded in consciousness research.

**Keywords:** Cognitive Architecture, Consciousness, Global Workspace Theory, Large Language Models, Attention Mechanisms, Metacognition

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
4. A framework for studying computational approaches to consciousness

The remainder of this paper is organized as follows: Section 2 reviews related work in cognitive architectures and consciousness theories. Section 3 describes the system architecture. Section 4 details the implementation. Section 5 discusses preliminary observations and evaluation. Section 6 concludes with future directions.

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

---

## 7. Conclusion and Future Work

We have presented CogAgent, a brain-inspired cognitive architecture that integrates Global Workspace Theory with Large Language Models. The system demonstrates how classical theories of consciousness can be operationalized in a computational framework, leveraging modern LLM capabilities for natural language understanding and reasoning.

Future work includes:

1. **Empirical evaluation**: Developing metrics for cognitive performance
2. **Scaling**: Testing with larger working memory capacities and more complex tasks
3. **Multi-agent systems**: Exploring consciousness in social contexts
4. **Alternative LLMs**: Testing with different language models
5. **Neuroscience validation**: Comparing system behavior with neural data

CogAgent represents a step toward understanding consciousness computationally. While the hard problem remains unsolved, functional architectures like CogAgent provide a framework for exploring the mechanisms of conscious processing.

---

## References

Anderson, J. R. (1993). Rules of the Mind. Lawrence Erlbaum Associates.

Baddeley, A. D. (1992). Working memory. *Science*, 255(5044), 556-559.

Baars, B. J. (1988). *A Cognitive Theory of Consciousness*. Cambridge University Press.

Baars, B. J. (2002). The conscious access hypothesis: Origins and recent evidence. *Trends in Cognitive Sciences*, 6(1), 47-52.

Bahdanau, D., Cho, K., & Bengio, Y. (2014). Neural machine translation by jointly learning to align and translate. *arXiv preprint arXiv:1409.0473*.

Brown, T. B., Mann, B., Ryder, N., Subbiah, M., Kaplan, J., Dhariwal, P., ... & Amodei, D. (2020). Language models are few-shot learners. *Advances in Neural Information Processing Systems*, 33, 1877-1901.

Chalmers, D. J. (1995). Facing up to the problem of consciousness. *Journal of Consciousness Studies*, 2(3), 200-219.

Dehaene, S. (2014). *Consciousness and the Brain: Deciphering How the Brain Codes Our Thoughts*. Viking.

Dehaene, S., & Naccache, L. (2001). Towards a cognitive neuroscience of consciousness: Basic evidence and a workspace framework. *Cognition*, 79(1-2), 1-37.

Dehaene, S., Changeux, J. P., & Naccache, L. (2011). The global neuronal workspace model of conscious access: From neuronal architectures to clinical applications. In *Characterizing Consciousness: From Cognition to the Clinic?* (pp. 55-84). Springer.

Ebbinghaus, H. (1885). *Über das Gedächtnis: Untersuchungen zur experimentellen Psychologie*. Duncker & Humblot.

Flavell, J. H. (1979). Metacognition and cognitive monitoring: A new area of cognitive-developmental inquiry. *American Psychologist*, 34(10), 906-911.

Garcez, A. d., Gori, M., Lamb, L. C., Serafini, L., Spranger, M., & Tran, S. N. (2019). Neural-symbolic computing: An effective methodology for principled integration of machine learning and reasoning. *Journal of Applied Logics*, 6(4), 611-631.

Laird, J. E., Newell, A., & Rosenbloom, P. S. (1987). SOAR: An architecture for general intelligence. *Artificial Intelligence*, 33(1), 1-64.

Lewis, P., Perez, E., Piktus, A., Petroni, F., Karpukhin, V., Goyal, N., ... & Kiela, D. (2020). Retrieval-augmented generation for knowledge-intensive NLP tasks. *Advances in Neural Information Processing Systems*, 33, 9459-9474.

Miller, G. A. (1956). The magical number seven, plus or minus two: Some limits on our capacity for processing information. *Psychological Review*, 63(2), 81-97.

Nagel, T. (1974). What is it like to be a bat? *The Philosophical Review*, 83(4), 435-450.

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
