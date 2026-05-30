# CognitiveAgent Demo
#
# Run with: mix run examples/demo.exs

IO.puts("""
╔═══════════════════════════════════════════════════════════════╗
║           CognitiveAgent - Brain-Inspired Architecture        ║
║                                                               ║
║  Based on Global Workspace Theory and Attention Mechanisms    ║
╚═══════════════════════════════════════════════════════════════╝
""")

# The agent is started by the application supervisor
# Let's use the default module names
agent = %{
  working_memory: CognitiveAgent.WorkingMemory,
  long_term_memory: CognitiveAgent.LongTermMemory,
  episodic_memory: CognitiveAgent.EpisodicMemory,
  attention: CognitiveAgent.Attention,
  workspace: CognitiveAgent.Workspace,
  metacognition: CognitiveAgent.Metacognition
}

IO.puts("  Agent started with subsystems: #{Map.keys(agent) |> Enum.join(", ")}")

IO.puts("\n🧠 Starting Cognitive Agent...")
IO.puts("=" |> String.duplicate(50))

# 1. Perceive some stimuli
IO.puts("\n1️⃣  PERCEIVING STIMULI")
IO.puts("-" |> String.duplicate(40))

stimuli = [
  "A loud crash outside the window",
  "The smell of coffee brewing",
  "A notification on the phone",
  "Warm sunlight on the face"
]

Enum.each(stimuli, fn stimulus ->
  result = CognitiveAgent.perceive(agent, stimulus, salience: :rand.uniform())
  IO.puts("  👁️  Perceived: #{result.perceived}")
  IO.puts("     Attention: #{result.attention}")
  IO.puts("     Workspace: #{result.workspace}")
  IO.puts("")
end)

# 2. Think about something
IO.puts("\n2️⃣  THINKING (VOLUNTARY PROCESSING)")
IO.puts("-" |> String.duplicate(40))

thoughts = [
  "What made that loud crash?",
  "I should investigate the noise",
  "Maybe it was just the wind"
]

Enum.each(thoughts, fn thought ->
  result = CognitiveAgent.think(agent, thought, salience: 0.8)
  IO.puts("  💭 Thought: #{result.thought}")
  IO.puts("     Strategy: #{result.strategy}")
  IO.puts("     LTM matches: #{length(result.long_term_memory)}")
  IO.puts("")
end)

# 3. Remember some facts
IO.puts("\n3️⃣  REMEMBERING FACTS")
IO.puts("-" |> String.duplicate(40))

facts = [
  {"Elixir runs on the BEAM VM", category: "technology"},
  {"The brain has 86 billion neurons", category: "science"},
  {"Consciousness remains a hard problem", category: "philosophy"}
]

Enum.each(facts, fn {fact, opts} ->
  {:ok, id} = CognitiveAgent.remember(agent, fact, opts)
  IO.puts("  📝 Remembered: #{fact} (id: #{id})")
end)

# 4. Check conscious state
IO.puts("\n4️⃣  CONSCIOUS STATE")
IO.puts("-" |> String.duplicate(40))

state = CognitiveAgent.conscious_state(agent)
IO.puts("  Is conscious: #{state.is_conscious}")
IO.puts("  Conscious items: #{length(state.conscious_content)}")
IO.puts("  Working memory: #{state.working_memory.current_size}/#{state.working_memory.capacity}")
IO.puts("  Attention focus: #{inspect(state.attention.primary)}")

# 5. Recall memories
IO.puts("\n5️⃣  RECALLING MEMORIES")
IO.puts("-" |> String.duplicate(40))

results = CognitiveAgent.recall(agent, "brain")
IO.puts("  Found in long-term: #{length(results.long_term)} memories")
IO.puts("  Found in episodic: #{length(results.episodic)} episodes")

Enum.each(results.long_term, fn item ->
  IO.puts("    - #{item.content}")
end)

# 6. Reflect on cognition
IO.puts("\n6️⃣  METACOGNITIVE REFLECTION")
IO.puts("-" |> String.duplicate(40))

reflection = CognitiveAgent.reflect(agent)
IO.puts("  Current strategy: #{reflection.reflection.current_strategy}")
IO.puts("  Cognitive history: #{reflection.reflection.cognitive_history_length} events")
IO.puts("  Working memory utilization: #{reflection.memory.working_memory.utilization}")
IO.puts("  Episodic memory size: #{reflection.memory.episodic_memory.size}")

# 7. Get episodic narrative
IO.puts("\n7️⃣  EPISODIC NARRATIVE (RECENT EXPERIENCES)")
IO.puts("-" |> String.duplicate(40))

narrative = CognitiveAgent.Memory.EpisodicMemory.get_narrative(CognitiveAgent.EpisodicMemory, 5)
IO.puts(narrative)

IO.puts("\n" <> ("=" |> String.duplicate(50)))
IO.puts("✨ Demo complete! The agent has processed stimuli,")
IO.puts("   thought, remembered, recalled, and reflected.")
IO.puts("")
IO.puts("   This demonstrates a functional cognitive architecture")
IO.puts("   inspired by theories of consciousness and mind.")
