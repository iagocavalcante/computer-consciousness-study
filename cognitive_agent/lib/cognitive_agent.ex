defmodule CognitiveAgent do
  @moduledoc """
  CognitiveAgent - A brain-inspired cognitive architecture in Elixir.

  This module provides the main interface for interacting with the
  cognitive agent. It orchestrates multiple cognitive subsystems:

  - **Working Memory**: Limited capacity buffer for current context
  - **Long-Term Memory**: Persistent storage with semantic retrieval
  - **Episodic Memory**: Memory of specific experiences
  - **Attention**: Salience-based attention allocation
  - **Global Workspace**: The "consciousness" broadcasting system
  - **Metacognition**: Self-monitoring and strategy selection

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

  ## Usage

      # Start the cognitive agent
      {:ok, agent} = CognitiveAgent.start_link()

      # Process a stimulus
      CognitiveAgent.perceive(agent, "A loud noise outside")

      # Think about something
      CognitiveAgent.think(agent, "What was that noise?")

      # Get current cognitive state
      CognitiveAgent.conscious_state(agent)
  """

  alias CognitiveAgent.{
    Memory.WorkingMemory,
    Memory.LongTermMemory,
    Memory.EpisodicMemory,
    Attention,
    Workspace,
    Metacognition
  }

  @doc """
  Start the cognitive agent with all subsystems.

  Returns a map of PIDs for each subsystem.
  """
  def start_link(_opts \\ []) do
    # Start PubSub if not already started
    unless Process.whereis(CognitiveAgent.PubSub) do
      Phoenix.PubSub.Supervisor.start_link(name: CognitiveAgent.PubSub)
    end

    # Start all subsystems
    {:ok, wm} = WorkingMemory.start_link(name: :cog_working_memory)
    {:ok, ltm} = LongTermMemory.start_link(name: :cog_long_term_memory)
    {:ok, em} = EpisodicMemory.start_link(name: :cog_episodic_memory)
    {:ok, attn} = Attention.start_link(name: :cog_attention)
    {:ok, ws} = Workspace.start_link(name: :cog_workspace)
    {:ok, meta} = Metacognition.start_link(name: :cog_metacognition)

    # Subscribe metacognition to workspace broadcasts
    Workspace.subscribe(ws, :metacognition)

    agent = %{
      working_memory: wm,
      long_term_memory: ltm,
      episodic_memory: em,
      attention: attn,
      workspace: ws,
      metacognition: meta
    }

    {:ok, agent}
  end

  @doc """
  Perceive a stimulus - process it through attention and memory.

  This models the perceptual process:
  1. Stimulus enters attention (bottom-up)
  2. If salient enough, enters working memory
  3. Gets broadcast to global workspace
  4. Gets recorded in episodic memory
  """
  def perceive(agent, stimulus, opts \\ []) do
    start_time = System.monotonic_time(:millisecond)
    salience = Keyword.get(opts, :salience, compute_salience(stimulus))
    emotion = Keyword.get(opts, :emotion, "neutral")

    # 1. Attention capture (bottom-up)
    attention_result = Attention.attend_bottom_up(
      agent.attention, stimulus, salience
    )

    # 2. If captured, enter working memory
    wm_result =
      if attention_result == :captured do
        WorkingMemory.store(
          agent.working_memory, stimulus, salience,
          source: "perception"
        )
      else
        :not_attended
      end

    # 3. If in working memory, broadcast to workspace
    ws_result =
      if wm_result == :ok do
        Workspace.submit(
          agent.workspace, stimulus, "perception", salience
        )
      else
        :not_broadcast
      end

    # 4. Record in episodic memory
    episode = EpisodicMemory.record(
      agent.episodic_memory, stimulus,
      context: %{type: :perception},
      emotion: emotion,
      importance: salience
    )

    # 5. Monitor with metacognition
    processing_time = (System.monotonic_time(:millisecond) - start_time) / 1000
    wm_stats = WorkingMemory.stats(agent.working_memory)
    Metacognition.monitor(
      agent.metacognition,
      wm_stats.utilization,
      [to_string(stimulus) |> String.slice(0, 50)],
      processing_time
    )

    %{
      perceived: stimulus,
      attention: attention_result,
      working_memory: wm_result,
      workspace: ws_result,
      episode: episode.id,
      salience: salience
    }
  end

  @doc """
  Think about something - voluntary cognitive processing.

  This models deliberate thinking:
  1. Direct attention top-down
  2. Search working memory
  3. Retrieve from long-term memory
  4. Integrate in workspace
  """
  def think(agent, thought, opts \\ []) do
    start_time = System.monotonic_time(:millisecond)
    salience = Keyword.get(opts, :salience, 0.7)

    # 1. Direct attention
    attention_result = Attention.attend_top_down(
      agent.attention, thought, salience,
      source: "voluntary"
    )

    # 2. Store in working memory
    wm_result = WorkingMemory.store(
      agent.working_memory, thought, salience,
      source: "thought"
    )

    # 3. Search long-term memory for related
    ltm_results = LongTermMemory.retrieve(
      agent.long_term_memory, to_string(thought),
      top_k: 3
    )

    # 4. Submit to workspace
    ws_result = Workspace.submit(
      agent.workspace, thought, "thought", salience
    )

    # 5. Record in episodic memory
    episode = EpisodicMemory.record(
      agent.episodic_memory, "Thought: #{thought}",
      context: %{type: :thought},
      emotion: "neutral",
      importance: salience
    )

    # 6. Monitor with metacognition
    processing_time = (System.monotonic_time(:millisecond) - start_time) / 1000
    strategy = Metacognition.select_strategy(
      agent.metacognition,
      %{type: :analytical}
    )

    wm_stats = WorkingMemory.stats(agent.working_memory)
    Metacognition.monitor(
      agent.metacognition,
      wm_stats.utilization,
      [to_string(thought) |> String.slice(0, 50)],
      processing_time
    )

    %{
      thought: thought,
      attention: attention_result,
      working_memory: wm_result,
      long_term_memory: ltm_results,
      workspace: ws_result,
      episode: episode.id,
      strategy: strategy
    }
  end

  @doc """
  Get the current conscious state of the agent.

  Returns what's currently "conscious" - in the global workspace.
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

  @doc """
  Reflect on cognitive processes.

  The agent examines its own thinking.
  """
  def reflect(agent) do
    reflection = Metacognition.reflect(agent.metacognition)
    wm_stats = WorkingMemory.stats(agent.working_memory)
    em_stats = EpisodicMemory.stats(agent.episodic_memory)
    ltm_stats = LongTermMemory.stats(agent.long_term_memory)

    %{
      reflection: reflection,
      memory: %{
        working_memory: wm_stats,
        episodic_memory: em_stats,
        long_term_memory: ltm_stats
      },
      attention: Attention.state(agent.attention),
      workspace: Workspace.state(agent.workspace)
    }
  end

  @doc """
  Remember something - consolidate to long-term memory.
  """
  def remember(agent, content, opts \\ []) do
    # Store in long-term memory
    {:ok, item_id} = LongTermMemory.store(
      agent.long_term_memory, content, opts
    )

    # Record the act of remembering
    EpisodicMemory.record(
      agent.episodic_memory, "Remembered: #{to_string(content) |> String.slice(0, 50)}",
      context: %{type: :memory_consolidation},
      importance: 0.6
    )

    {:ok, item_id}
  end

  @doc """
  Recall memories related to a query.
  """
  def recall(agent, query) do
    # Search long-term memory
    ltm_results = LongTermMemory.retrieve(
      agent.long_term_memory, query, top_k: 5
    )

    # Search episodic memory
    em_results = EpisodicMemory.recall_by_keyword(
      agent.episodic_memory, query
    )

    # Rehearse retrieved items in working memory
    Enum.each(ltm_results, fn item ->
      WorkingMemory.store(
        agent.working_memory, item.content, 0.6,
        source: "recall"
      )
    end)

    %{
      long_term: ltm_results,
      episodic: em_results,
      working_memory_updated: true
    }
  end

  # Private Functions

  defp compute_salience(stimulus) do
    # Simple salience computation based on stimulus properties
    stimulus_str = to_string(stimulus)

    base_salience = 0.5
    salience = base_salience

    # Longer stimuli might be more complex/important
    salience = salience + min(0.2, String.length(stimulus_str) / 500)

    # Emotional words increase salience
    emotional_words = ["danger", "warning", "important", "urgent", "love", "fear", "happy", "sad"]
    has_emotion = Enum.any?(emotional_words, fn word ->
      String.contains?(String.downcase(stimulus_str), word)
    end)
    salience = if has_emotion, do: salience + 0.2, else: salience

    # Questions increase salience
    salience = if String.contains?(stimulus_str, "?"), do: salience + 0.1, else: salience

    min(1.0, max(0.1, salience))
  end
end
