# LLM-Enhanced CognitiveAgent Demo
#
# This demo shows how the cognitive agent uses OpenAI for:
# - Perception analysis
# - Reasoning and thinking
# - Embedding-based memory retrieval
# - Metacognitive reflection
#
# Prerequisites:
#   export OPENAI_API_KEY="sk-..."
#
# Run with: mix run examples/llm_demo.exs

IO.puts("""
╔═══════════════════════════════════════════════════════════════╗
║        LLM-Enhanced CognitiveAgent Demo                       ║
║                                                               ║
║  Integrating OpenAI with brain-inspired architecture          ║
╚═══════════════════════════════════════════════════════════════╝
""")

# Check for API key
api_key = System.get_env("OPENAI_API_KEY")

unless api_key do
  IO.puts("ERROR: OPENAI_API_KEY environment variable not set!")
  IO.puts("")
  IO.puts("Set it with:")
  IO.puts("  export OPENAI_API_KEY=\"sk-...\"")
  System.halt(1)
end

IO.puts("OpenAI API key found: #{String.slice(api_key, 0, 8)}...")
IO.puts("")

# Start the LLM cognitive agent
{:ok, agent} = CognitiveAgent.LLMCognitiveAgent.start_link()

IO.puts("🧠 LLM Cognitive Agent started!")
IO.puts("=" |> String.duplicate(50))

# 1. Perceive with LLM analysis
IO.puts("\n1️⃣  LLM-ENHANCED PERCEPTION")
IO.puts("-" |> String.duplicate(40))

stimuli = [
  "A sudden loud crash from the kitchen, like glass breaking",
  "The smell of smoke coming from outside",
  "A gentle melody playing in the distance"
]

Enum.each(stimuli, fn stimulus ->
  IO.puts("\n  👁️  Stimulus: #{stimulus}")
  IO.puts("  Analyzing with LLM...")

  result = CognitiveAgent.LLMCognitiveAgent.perceive(agent, stimulus)

  IO.puts("  📊 Analysis:")
  IO.puts("     Perception: #{result.perception}")
  IO.puts("     Salience: #{result.salience}")
  IO.puts("     Emotion: #{result.emotion}")

  if result.related_memories != [] do
    IO.puts("     Related memories: #{inspect(result.related_memories)}")
  end
end)

# 2. Think with LLM reasoning
IO.puts("\n\n2️⃣  LLM-POWERED THINKING")
IO.puts("-" |> String.duplicate(40))

thoughts = [
  "What could have caused that crash in the kitchen?",
  "Is the smoke smell something to be concerned about?",
  "What does this pattern of events suggest?"
]

Enum.each(thoughts, fn thought ->
  IO.puts("\n  💭 Thinking: #{thought}")
  IO.puts("  Reasoning with LLM...")

  result = CognitiveAgent.LLMCognitiveAgent.think(agent, thought)

  IO.puts("  🧠 Reasoning:")
  IO.puts("     Strategy: #{result.strategy}")
  IO.puts("     Confidence: #{result.confidence}")
  IO.puts("     Conclusion: #{result.conclusion}")
  IO.puts("     Time: #{Float.round(result.processing_time, 2)}s")
end)

# 3. Remember with embeddings
IO.puts("\n\n3️⃣  REMEMBERING WITH EMBEDDINGS")
IO.puts("-" |> String.duplicate(40))

facts = [
  "Glass breaking is often caused by impact or thermal stress",
  "Smoke smells can indicate fire, cooking, or electrical issues",
  "Patterns of unusual events may suggest a common cause",
  "The kitchen crash was caused by a cat knocking over a glass",
  "The smoke was from a neighbor's barbecue"
]

Enum.each(facts, fn fact ->
  IO.puts("\n  📝 Remembering: #{fact}")

  case CognitiveAgent.LLMCognitiveAgent.remember(agent, fact) do
    {:ok, id} ->
      IO.puts("     Stored with embedding (id: #{id})")
    {:error, reason} ->
      IO.puts("     Error: #{inspect(reason)}")
  end
end)

# 4. Semantic recall
IO.puts("\n\n4️⃣  SEMANTIC RECALL")
IO.puts("-" |> String.duplicate(40))

queries = [
  "What broke in the kitchen?",
  "Why was there smoke?",
  "What animals were involved?"
]

Enum.each(queries, fn query ->
  IO.puts("\n  🔍 Query: #{query}")
  IO.puts("  Searching with embeddings...")

  results = CognitiveAgent.LLMCognitiveAgent.recall(agent, query)

  IO.puts("  Found #{length(results.long_term)} long-term memories:")
  Enum.each(results.long_term, fn item ->
    IO.puts("    - #{item.content}")
  end)

  if results.episodic != [] do
    IO.puts("  Found #{length(results.episodic)} episodic memories")
  end
end)

# 5. Metacognitive reflection
IO.puts("\n\n5️⃣  METACOGNITIVE REFLECTION")
IO.puts("-" |> String.duplicate(40))

IO.puts("  Reflecting on cognitive processes...")

reflection = CognitiveAgent.LLMCognitiveAgent.reflect(agent)

IO.puts("\n  🪞 Reflection:")
if is_map(reflection.reflection) do
  IO.puts("     Analysis: #{Map.get(reflection.reflection, "analysis", "N/A")}")
  IO.puts("     Effectiveness: #{Map.get(reflection.reflection, "effectiveness", "N/A")}")

  improvements = Map.get(reflection.reflection, "improvements", [])
  if improvements != [] do
    IO.puts("     Suggested improvements:")
    Enum.each(improvements, fn imp ->
      IO.puts("       - #{imp}")
    end)
  end
end

# 6. Conscious state
IO.puts("\n\n6️⃣  CONSCIOUS STATE")
IO.puts("-" |> String.duplicate(40))

state = CognitiveAgent.LLMCognitiveAgent.conscious_state(agent)
IO.puts("  Is conscious: #{state.is_conscious}")
IO.puts("  Conscious items: #{length(state.conscious_content)}")
IO.puts("  Working memory: #{state.working_memory.current_size}/#{state.working_memory.capacity}")

IO.puts("\n" <> ("=" |> String.duplicate(50)))
IO.puts("✨ LLM-Enhanced Demo complete!")
IO.puts("")
IO.puts("   The agent used OpenAI to:")
IO.puts("   - Analyze perceptions with NLU")
IO.puts("   - Reason step-by-step about problems")
IO.puts("   - Store and retrieve memories by meaning")
IO.puts("   - Reflect on its own cognitive processes")
