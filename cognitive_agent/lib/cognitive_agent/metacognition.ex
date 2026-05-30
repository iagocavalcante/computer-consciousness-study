defmodule CognitiveAgent.Metacognition do
  @moduledoc """
  Metacognition - Thinking about thinking.

  The agent's ability to:
  1. Monitor its own cognitive processes
  2. Estimate confidence in its outputs
  3. Select strategies for different tasks
  4. Reflect on its own reasoning

  This gives the agent a sense of "self-awareness" -
  not phenomenal consciousness, but functional self-monitoring.

  ## Usage

      {:ok, meta} = Metacognition.start_link()
      Metacognition.monitor(meta, 0.5, [:perception], 1.2)
      confidence = Metacognition.estimate_confidence(meta, "answer")
  """

  use GenServer

  defmodule ConfidenceEstimate do
    @moduledoc "Confidence in a cognitive output."
    defstruct [:content, :confidence, :reasoning, :factors]
  end

  defmodule CognitiveState do
    @moduledoc "Snapshot of cognitive state."
    defstruct [:timestamp, :working_memory_load, :attention_focus, :active_strategy, :confidence, :processing_time]
  end

  @strategies [:analytical, :intuitive, :creative, :deliberative, :retrieval]

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc "Monitor current cognitive state."
  def monitor(pid \\ __MODULE__, wm_load, attention_focus, processing_time) do
    GenServer.call(pid, {:monitor, wm_load, attention_focus, processing_time})
  end

  @doc "Estimate confidence in a cognitive output."
  def estimate_confidence(pid \\ __MODULE__, output, context \\ %{}) do
    GenServer.call(pid, {:estimate_confidence, output, context})
  end

  @doc "Select a cognitive strategy."
  def select_strategy(pid \\ __MODULE__, task_context \\ %{}) do
    GenServer.call(pid, {:select_strategy, task_context})
  end

  @doc "Record outcome of a strategy."
  def record_outcome(pid \\ __MODULE__, strategy, success) do
    GenServer.call(pid, {:record_outcome, strategy, success})
  end

  @doc "Reflect on cognitive processes."
  def reflect(pid \\ __MODULE__) do
    GenServer.call(pid, :reflect)
  end

  @doc "Get metacognitive state."
  def state(pid \\ __MODULE__) do
    GenServer.call(pid, :state)
  end

  # Server (Callbacks)

  @impl true
  def init(_opts) do
    state = %{
      cognitive_history: [],
      strategy_performance: Map.new(@strategies, &{&1, []}),
      current_strategy: :analytical,
      self_model: %{
        strengths: [],
        weaknesses: [],
        preferences: %{}
      }
    }

    {:ok, state}
  end

  @impl true
  def handle_call({:monitor, wm_load, attention_focus, processing_time}, _from, state) do
    cognitive_state = %CognitiveState{
      timestamp: DateTime.utc_now(),
      working_memory_load: wm_load,
      attention_focus: attention_focus,
      active_strategy: state.current_strategy,
      processing_time: processing_time
    }

    new_history = [cognitive_state | state.cognitive_history] |> Enum.take(100)
    new_state = %{state | cognitive_history: new_history}

    {:reply, cognitive_state, new_state}
  end

  @impl true
  def handle_call({:estimate_confidence, output, context}, _from, state) do
    factors = %{}
    confidence = 0.5

    # Factor 1: Working memory load
    {confidence, factors} =
      case List.first(state.cognitive_history) do
        nil -> {confidence, factors}
        latest ->
          wm_factor = 1.0 - latest.working_memory_load
          {confidence + (wm_factor - 0.5) * 0.2, Map.put(factors, :working_memory, wm_factor)}
      end

    # Factor 2: Processing time
    {confidence, factors} =
      case List.first(state.cognitive_history) do
        nil -> {confidence, factors}
        latest ->
          time_factor = 1.0 - abs(latest.processing_time - 1.0) / 2.0
          time_factor = max(0.0, time_factor)
          {confidence + (time_factor - 0.5) * 0.1, Map.put(factors, :processing_time, time_factor)}
      end

    # Factor 3: Strategy appropriateness
    strategy_factor = get_strategy_appropriateness(state.current_strategy, context)
    confidence = confidence + (strategy_factor - 0.5) * 0.2
    factors = Map.put(factors, :strategy, strategy_factor)

    confidence = max(0.0, min(1.0, confidence))

    estimate = %ConfidenceEstimate{
      content: output,
      confidence: confidence,
      reasoning: "Based on #{map_size(factors)} factors",
      factors: factors
    }

    {:reply, estimate, state}
  end

  @impl true
  def handle_call({:select_strategy, task_context}, _from, state) do
    strategy = do_select_strategy(task_context, state)
    {:reply, strategy, %{state | current_strategy: strategy}}
  end

  @impl true
  def handle_call({:record_outcome, strategy, success}, _from, state) do
    current = Map.get(state.strategy_performance, strategy, [])
    new_outcomes = [success | current] |> Enum.take(50)
    new_performance = Map.put(state.strategy_performance, strategy, new_outcomes)

    {:reply, :ok, %{state | strategy_performance: new_performance}}
  end

  @impl true
  def handle_call(:reflect, _from, state) do
    strategy_performance =
      state.strategy_performance
      |> Enum.map(fn {strategy, outcomes} ->
        avg = if outcomes == [], do: 0.0, else: Enum.sum(outcomes) / length(outcomes)
        {strategy, %{avg_success: avg, uses: length(outcomes)}}
      end)
      |> Map.new()

    reflection = %{
      current_strategy: state.current_strategy,
      cognitive_history_length: length(state.cognitive_history),
      strategy_performance: strategy_performance,
      self_model: state.self_model
    }

    {:reply, reflection, state}
  end

  @impl true
  def handle_call(:state, _from, state) do
    meta_state = %{
      strategy: state.current_strategy,
      history_size: length(state.cognitive_history),
      reflection: %{
        current_strategy: state.current_strategy,
        history_size: length(state.cognitive_history)
      }
    }

    {:reply, meta_state, state}
  end

  # Private Functions

  defp do_select_strategy(task_context, state) do
    task_type = Map.get(task_context, :type, :general)

    case task_type do
      t when t in [:math, :logic] -> :analytical
      t when t in [:creative, :brainstorm] -> :creative
      t when t in [:quick, :simple] -> :intuitive
      t when t in [:complex, :important] -> :deliberative
      _ -> get_best_strategy(state.strategy_performance)
    end
  end

  defp get_best_strategy(performance) do
    performance
    |> Enum.map(fn {strategy, outcomes} ->
      avg = if outcomes == [], do: 0.0, else: Enum.sum(outcomes) / length(outcomes)
      {strategy, avg}
    end)
    |> Enum.max_by(fn {_, avg} -> avg end)
    |> elem(0)
  end

  defp get_strategy_appropriateness(strategy, context) do
    task_type = Map.get(context, :type, :general)

    strategy_task_map = %{
      analytical: [:math, :logic, :analysis],
      creative: [:creative, :brainstorm, :design],
      intuitive: [:quick, :simple, :pattern],
      deliberate: [:complex, :important, :careful]
    }

    if task_type in Map.get(strategy_task_map, strategy, []) do
      0.8
    else
      0.4
    end
  end
end
