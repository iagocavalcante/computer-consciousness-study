# CognitiveAgent

A brain-inspired cognitive architecture in Elixir, implementing theories from neuroscience and philosophy of mind.

## Architecture

Based on Global Workspace Theory (Baars) and attention mechanisms:

```
┌─────────────────────────────────────────────────────────────┐
│                    Cognitive Agent                           │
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
│                   │  Workspace  │ ◄─── "Consciousness"     │
│                   │ (Broadcast) │                           │
│                   └──────┬──────┘                           │
│                          │                                  │
│                   ┌──────┴──────┐                           │
│                   │Metacognition│                           │
│                   │  (Monitor)  │                           │
│                   └─────────────┘                           │
└─────────────────────────────────────────────────────────────┘
```

## Cognitive Subsystems

### Memory Systems

| Module | Capacity | Access | Purpose |
|--------|----------|--------|---------|
| WorkingMemory | 7 ± 2 items | Fast | Current context, conscious processing |
| LongTermMemory | Unlimited | Slow | Facts, knowledge, semantic memory |
| EpisodicMemory | ~1000 episodes | Medium | Personal experiences, temporal order |

### Attention Mechanism

- **Bottom-up**: Involuntary capture by salient stimuli
- **Top-down**: Voluntary, goal-directed attention
- **Competition**: Multiple stimuli compete for limited focus capacity
- **Inhibition of return**: Recently attended items less likely to re-capture

### Global Workspace (Consciousness)

Based on Baars' Global Workspace Theory:
- Modules submit content to compete for workspace entry
- Winners get broadcast to all subscribers
- Information in workspace is "conscious" - available to all modules
- Enables flexible, integrated processing

### Metacognition

Self-monitoring and control:
- **Confidence estimation**: How sure are we about outputs?
- **Strategy selection**: Which cognitive strategy to use?
- **Reflection**: Examining our own thinking processes

## Usage

### Starting the Agent

```elixir
# Start the cognitive agent (auto-started with application)
{:ok, agent} = CognitiveAgent.start_link()
```

### Perceiving Stimuli

```elixir
# Perceive something (bottom-up attention)
result = CognitiveAgent.perceive(agent, "A loud noise outside")
#=> %{
#=>   perceived: "A loud noise outside",
#=>   attention: :captured,
#=>   working_memory: :ok,
#=>   workspace: :entered,
#=>   episode: "ep_0",
#=>   salience: 0.7
#=> }
```

### Thinking (Voluntary Processing)

```elixir
# Think about something (top-down attention)
result = CognitiveAgent.think(agent, "What was that noise?")
#=> %{
#=>   thought: "What was that noise?",
#=>   attention: :focused,
#=>   working_memory: :ok,
#=>   long_term_memory: [...],
#=>   workspace: :entered,
#=>   episode: "ep_1",
#=>   strategy: :analytical
#=> }
```

### Checking Conscious State

```elixir
# What's currently "conscious"?
state = CognitiveAgent.conscious_state(agent)
#=> %{
#=>   is_conscious: true,
#=>   conscious_content: [...],
#=>   attention: %{...},
#=>   working_memory: %{...},
#=>   metacognition: %{...}
#=> }
```

### Remembering and Recalling

```elixir
# Remember something (consolidate to long-term memory)
{:ok, id} = CognitiveAgent.remember(agent, "Elixir is a functional language",
  category: "fact",
  metadata: %{source: "learning"}
})

# Recall memories
results = CognitiveAgent.recall(agent, "Elixir")
#=> %{
#=>   long_term: [...],
#=>   episodic: [...],
#=>   working_memory_updated: true
#=> }
```

### Reflecting

```elixir
# Reflect on cognitive processes
reflection = CognitiveAgent.reflect(agent)
#=> %{
#=>   reflection: %{...},
#=>   memory: %{...},
#=>   attention: %{...},
#=>   workspace: %{...}
#=> }
```

## Direct Subsystem Access

You can also interact with individual subsystems:

```elixir
# Working Memory
CognitiveAgent.WorkingMemory.store(:cog_working_memory, "item", 0.8, source: "test")
CognitiveAgent.WorkingMemory.retrieve(:cog_working_memory, top_k: 3)
CognitiveAgent.WorkingMemory.stats(:cog_working_memory)

# Attention
CognitiveAgent.Attention.attend_bottom_up(:cog_attention, "stimulus", 0.9)
CognitiveAgent.Attention.attend_top_down(:cog_attention, "target", 0.8)
CognitiveAgent.Attention.primary_focus(:cog_attention)

# Episodic Memory
CognitiveAgent.EpisodicMemory.record(:cog_episodic_memory, "event", emotion: "happy")
CognitiveAgent.EpisodicMemory.recall_recent(:cog_episodic_memory, 5)
CognitiveAgent.EpisodicMemory.get_narrative(:cog_episodic_memory)

# Metacognition
CognitiveAgent.Metacognition.select_strategy(:cog_metacognition, %{type: :complex})
CognitiveAgent.Metacognition.reflect(:cog_metacognition)
```

## Theoretical Foundations

This implementation draws from:

1. **Global Workspace Theory** (Baars, 1988): Consciousness as global broadcast
2. **Attention Networks** (Posner): Alerting, orienting, executive
3. **Working Memory Model** (Baddeley): Limited capacity buffer
4. **Episodic Memory** (Tulving): Personal experiences with temporal context
5. **Metacognition** (Flavell): Thinking about thinking

## Running

```bash
# Compile
mix compile

# Run interactively
iex -S mix

# Start the agent and play with it
iex> {:ok, agent} = CognitiveAgent.start_link()
iex> CognitiveAgent.perceive(agent, "Hello world")
iex> CognitiveAgent.conscious_state(agent)
```

## Research References

- Baars, B. (1988). *A Cognitive Theory of Consciousness*
- Posner, M. (1980). Orienting of Attention
- Baddeley, A. (1992). Working Memory
- Tulving, E. (1972). Episodic and Semantic Memory
- Tononi, G. (2004). An Information Integration Theory of Consciousness

## License

MIT
