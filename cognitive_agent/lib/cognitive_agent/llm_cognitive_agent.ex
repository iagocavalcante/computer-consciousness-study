defmodule CognitiveAgent.LLMCognitiveAgent do
  @moduledoc """
  LLM-Enhanced Cognitive Agent.

  Extends the base cognitive agent with LLM capabilities:
  - Natural language understanding for perception
  - LLM-powered reasoning and thinking
  - Embedding-based semantic memory retrieval
  - Metacognitive reflection via LLM

  ## Usage

      {:ok, agent} = CognitiveAgent.LLMCognitiveAgent.start_link()

      # Perceive with LLM analysis
      CognitiveAgent.LLMCognitiveAgent.perceive(agent, "A strange sound in the night")

      # Think with LLM reasoning
      CognitiveAgent.LLMCognitiveAgent.think(agent, "What could that sound be?")

      # Remember with embedding
      CognitiveAgent.LLMCognitiveAgent.remember(agent, "The sound was a owl")

      # Recall by semantic similarity
      CognitiveAgent.LLMCognitiveAgent.recall(agent, "nocturnal animals")
  """

  alias CognitiveAgent.{
    Memory.WorkingMemory,
    Memory.LongTermMemory,
    Memory.EpisodicMemory,
    Attention,
    Workspace,
    Metacognition,
    LLM
  }

  @doc """
  Start the LLM-enhanced cognitive agent.
  """
  def start_link(_opts \\ []) do
    # Start PubSub if not already started
    unless Process.whereis(CognitiveAgent.PubSub) do
      Phoenix.PubSub.Supervisor.start_link(name: CognitiveAgent.PubSub)
    end

    # Start all subsystems
    {:ok, wm} = WorkingMemory.start_link(name: :llm_working_memory)
    {:ok, ltm} = LongTermMemory.start_link(name: :llm_long_term_memory)
    {:ok, em} = EpisodicMemory.start_link(name: :llm_episodic_memory)
    {:ok, attn} = Attention.start_link(name: :llm_attention)
    {:ok, ws} = Workspace.start_link(name: :llm_workspace)
    {:ok, meta} = Metacognition.start_link(name: :llm_metacognition)

    # Subscribe metacognition to workspace broadcasts
    Workspace.subscribe(ws, :llm_metacognition)

    agent = %{
      working_memory: wm,
      long_term_memory: ltm,
      episodic_memory: em,
      attention: attn,
      workspace: ws,
      metacognition: meta,
      llm_enabled: true
    }

    {:ok, agent}
  end

  @doc """
  Perceive a stimulus with LLM-enhanced analysis.

  The LLM analyzes the stimulus to determine:
  - What is being perceived
  - How salient it is
  - What emotion it evokes
  - Related memories
  """
  def perceive(agent, stimulus, opts \\ []) do
    start_time = System.monotonic_time(:millisecond)

    # Get LLM analysis of the stimulus
    {:ok, analysis} = LLM.perceive_with_llm(stimulus, opts)

    salience = Map.get(analysis, "salience", 0.5)
    emotion = Map.get(analysis, "emotion", "neutral")
    perception = Map.get(analysis, "perception", stimulus)
    related = Map.get(analysis, "related_memories", [])

    # Store in working memory
    wm_result = WorkingMemory.store(
      agent.working_memory,
      %{original: stimulus, perception: perception, analysis: analysis},
      salience,
      source: "llm_perception"
    )

    # Attention capture
    attention_result = Attention.attend_bottom_up(
      agent.attention, perception, salience
    )

    # Submit to workspace
    ws_result = Workspace.submit(
      agent.workspace,
      %{perception: perception, salience: salience, emotion: emotion},
      "llm_perception",
      salience
    )

    # Record in episodic memory
    episode = EpisodicMemory.record(
      agent.episodic_memory,
      "Perceived: #{perception}",
      context: %{type: :llm_perception, analysis: analysis},
      emotion: emotion,
      importance: salience
    )

    # Store in long-term memory with embedding if available
    ltm_result = store_with_embedding(agent, perception, "perception", analysis)

    # Monitor with metacognition
    processing_time = (System.monotonic_time(:millisecond) - start_time) / 1000
    wm_stats = WorkingMemory.stats(agent.working_memory)
    Metacognition.monitor(
      agent.metacognition,
      wm_stats.utilization,
      [perception],
      processing_time
    )

    %{
      stimulus: stimulus,
      perception: perception,
      salience: salience,
      emotion: emotion,
      related_memories: related,
      attention: attention_result,
      working_memory: wm_result,
      workspace: ws_result,
      episode: episode.id,
      long_term_memory: ltm_result
    }
  end

  @doc """
  Think about a topic with LLM-powered reasoning.

  The LLM provides:
  - Step-by-step reasoning
  - Strategy recommendation
  - Confidence estimation
  """
  def think(agent, topic, opts \\ []) do
    start_time = System.monotonic_time(:millisecond)

    # Gather context from working memory and episodic memory
    wm_items = WorkingMemory.retrieve(agent.working_memory, top_k: 3)
    recent_episodes = EpisodicMemory.recall_recent(agent.episodic_memory, 3)

    context = %{
      working_memory: Enum.map(wm_items, &to_string(&1.content)),
      recent_experiences: Enum.map(recent_episodes, & &1.content)
    }

    # Get LLM reasoning
    {:ok, reasoning} = LLM.think_with_llm(topic, context, opts)

    strategy = String.to_atom(Map.get(reasoning, "strategy", "analytical"))
    confidence = Map.get(reasoning, "confidence", 0.5)
    conclusion = Map.get(reasoning, "conclusion", topic)

    # Store in working memory
    WorkingMemory.store(
      agent.working_memory,
      %{topic: topic, reasoning: reasoning, conclusion: conclusion},
      confidence,
      source: "llm_thinking"
    )

    # Attention
    Attention.attend_top_down(agent.attention, topic, confidence, source: "llm_thinking")

    # Workspace
    Workspace.submit(
      agent.workspace,
      %{thought: conclusion, strategy: strategy, confidence: confidence},
      "llm_thinking",
      confidence
    )

    # Select strategy with metacognition
    Metacognition.select_strategy(agent.metacognition, %{type: strategy})

    # Record outcome
    Metacognition.record_outcome(agent.metacognition, strategy, confidence)

    # Episode
    episode = EpisodicMemory.record(
      agent.episodic_memory,
      "Thought about: #{topic} -> #{conclusion}",
      context: %{type: :llm_thinking, reasoning: reasoning},
      importance: confidence
    )

    # Remember the conclusion
    store_with_embedding(agent, conclusion, "thought", reasoning)

    processing_time = (System.monotonic_time(:millisecond) - start_time) / 1000

    %{
      topic: topic,
      reasoning: reasoning,
      conclusion: conclusion,
      strategy: strategy,
      confidence: confidence,
      processing_time: processing_time,
      episode: episode.id
    }
  end

  @doc """
  Remember something with embedding for semantic retrieval.

  Computes an embedding for the content and stores it in long-term memory.
  """
  def remember(agent, content, opts \\ []) do
    # Compute embedding
    case LLM.embed(to_string(content)) do
      {:ok, embedding} ->
        {:ok, id} = LongTermMemory.store(
          agent.long_term_memory,
          content,
          Keyword.merge(opts, embedding: embedding)
        )

        EpisodicMemory.record(
          agent.episodic_memory,
          "Remembered: #{to_string(content) |> String.slice(0, 50)}",
          context: %{type: :memory_consolidation},
          importance: 0.6
        )

        {:ok, id}

      {:error, _reason} ->
        # Fallback to storing without embedding
        {:ok, id} = LongTermMemory.store(agent.long_term_memory, content, opts)
        {:ok, id}
    end
  end

  @doc """
  Recall memories by semantic similarity.

  Uses embeddings to find memories related to the query.
  """
  def recall(agent, query, opts \\ []) do
    # Compute query embedding
    case LLM.embed(query) do
      {:ok, query_embedding} ->
        # Semantic search
        ltm_results = LongTermMemory.retrieve(
          agent.long_term_memory,
          query,
          Keyword.merge(opts, embedding: query_embedding, top_k: 5)
        )

        # Also do keyword search
        keyword_results = LongTermMemory.retrieve(
          agent.long_term_memory,
          query,
          Keyword.merge(opts, top_k: 3)
        )

        # Combine and deduplicate
        all_results = (ltm_results ++ keyword_results)
        |> Enum.uniq_by(& &1.id)
        |> Enum.sort_by(& &1.strength, :desc)
        |> Enum.take(5)

        # Search episodic memory
        em_results = EpisodicMemory.recall_by_keyword(
          agent.episodic_memory,
          query
        )

        # Rehearse in working memory
        Enum.each(all_results, fn item ->
          WorkingMemory.store(
            agent.working_memory,
            item.content,
            0.6,
            source: "recall"
          )
        end)

        %{
          long_term: all_results,
          episodic: em_results,
          query: query
        }

      {:error, _reason} ->
        # Fallback to keyword search
        ltm_results = LongTermMemory.retrieve(
          agent.long_term_memory, query, Keyword.merge(opts, top_k: 5)
        )

        em_results = EpisodicMemory.recall_by_keyword(
          agent.episodic_memory, query
        )

        %{
          long_term: ltm_results,
          episodic: em_results,
          query: query
        }
    end
  end

  @doc """
  Reflect on cognitive processes using LLM.

  The LLM analyzes the agent's own cognitive state and provides insights.
  """
  def reflect(agent, opts \\ []) do
    # Gather cognitive state
    wm_stats = WorkingMemory.stats(agent.working_memory)
    em_stats = EpisodicMemory.stats(agent.episodic_memory)
    ltm_stats = LongTermMemory.stats(agent.long_term_memory)
    attention_state = Attention.state(agent.attention)
    workspace_state = Workspace.state(agent.workspace)
    meta_state = Metacognition.state(agent.metacognition)

    cognitive_state = %{
      working_memory: wm_stats,
      episodic_memory: em_stats,
      long_term_memory: ltm_stats,
      attention: attention_state,
      workspace: workspace_state,
      metacognition: meta_state
    }

    # Get LLM reflection
    {:ok, reflection} = LLM.reflect_with_llm(cognitive_state, opts)

    # Record the reflection as an episode
    EpisodicMemory.record(
      agent.episodic_memory,
      "Reflected on cognitive state",
      context: %{type: :reflection, analysis: reflection},
      importance: 0.7
    )

    %{
      cognitive_state: cognitive_state,
      reflection: reflection
    }
  end

  @doc """
  Get the current conscious state.
  """
  def conscious_state(agent) do
    %{
      is_conscious: Workspace.conscious?(agent.workspace),
      conscious_content: Workspace.conscious_content(agent.workspace),
      attention: Attention.state(agent.attention),
      working_memory: WorkingMemory.stats(agent.working_memory),
      metacognition: Metacognition.state(agent.metacognition)
    }
  end

  # Private Functions

  defp store_with_embedding(agent, content, category, metadata) do
    case LLM.embed(to_string(content)) do
      {:ok, embedding} ->
        LongTermMemory.store(
          agent.long_term_memory,
          content,
          category: category,
          embedding: embedding,
          metadata: metadata
        )

      {:error, _} ->
        LongTermMemory.store(
          agent.long_term_memory,
          content,
          category: category,
          metadata: metadata
        )
    end
  end
end
