defmodule CognitiveAgent.Memory.EpisodicMemory do
  @moduledoc """
  Episodic Memory - Memory of specific experiences and events.

  Models Tulving's episodic memory - personal experiences tied to
  specific times and places. This gives a sense of autobiographical continuity.

  Key properties:
  - Temporal organization (events in sequence)
  - Context-rich (who, what, when, where, why)
  - Emotional tagging
  - Re-experiencing / mental time travel
  """

  use GenServer

  defmodule Episode do
    @moduledoc "A single episodic memory."
    defstruct [:id, :content, :timestamp, :context, :emotion, :importance, :details, :related_episodes]
  end

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc "Record a new episode."
  def record(pid \\ __MODULE__, content, opts \\ []) do
    GenServer.call(pid, {:record, content, opts})
  end

  @doc "Recall recent episodes."
  def recall_recent(pid \\ __MODULE__, n \\ 5) do
    GenServer.call(pid, {:recall_recent, n})
  end

  @doc "Recall episodes by emotion."
  def recall_by_emotion(pid \\ __MODULE__, emotion) do
    GenServer.call(pid, {:recall_by_emotion, emotion})
  end

  @doc "Recall episodes by keyword."
  def recall_by_keyword(pid \\ __MODULE__, keyword) do
    GenServer.call(pid, {:recall_by_keyword, keyword})
  end

  @doc "Get a narrative of recent episodes."
  def get_narrative(pid \\ __MODULE__, last_n \\ 10) do
    GenServer.call(pid, {:get_narrative, last_n})
  end

  @doc "Get memory statistics."
  def stats(pid \\ __MODULE__) do
    GenServer.call(pid, :stats)
  end

  # Server (Callbacks)

  @impl true
  def init(opts) do
    max_episodes = Keyword.get(opts, :max_episodes, 1000)

    state = %{
      max_episodes: max_episodes,
      episodes: [],
      counter: 0
    }

    {:ok, state}
  end

  @impl true
  def handle_call({:record, content, opts}, _from, state) do
    episode = %Episode{
      id: "ep_#{state.counter}",
      content: content,
      timestamp: DateTime.utc_now(),
      context: Keyword.get(opts, :context, %{}),
      emotion: Keyword.get(opts, :emotion, "neutral"),
      importance: Keyword.get(opts, :importance, 0.5),
      details: [],
      related_episodes: []
    }

    new_episodes = [episode | state.episodes]

    # Prune if over capacity
    new_episodes =
      if length(new_episodes) > state.max_episodes do
        prune_episodes(new_episodes, state.max_episodes)
      else
        new_episodes
      end

    new_state = %{state |
      episodes: new_episodes,
      counter: state.counter + 1
    }

    {:reply, episode, new_state}
  end

  @impl true
  def handle_call({:recall_recent, n}, _from, state) do
    recent = Enum.take(state.episodes, n)
    {:reply, recent, state}
  end

  @impl true
  def handle_call({:recall_by_emotion, emotion}, _from, state) do
    matching = Enum.filter(state.episodes, &(&1.emotion == emotion))
    {:reply, matching, state}
  end

  @impl true
  def handle_call({:recall_by_keyword, keyword}, _from, state) do
    keyword_lower = String.downcase(keyword)
    matching = Enum.filter(state.episodes, fn ep ->
      String.contains?(String.downcase(ep.content), keyword_lower)
    end)
    {:reply, matching, state}
  end

  @impl true
  def handle_call({:get_narrative, last_n}, _from, state) do
    recent = Enum.take(state.episodes, last_n)

    narrative =
      recent
      |> Enum.map(fn ep ->
        time = DateTime.to_string(ep.timestamp) |> String.slice(0, 16)
        emotion = if ep.emotion != "neutral", do: " [#{ep.emotion}]", else: ""
        "#{time}#{emotion}: #{ep.content}"
      end)
      |> Enum.join("\n")

    {:reply, narrative, state}
  end

  @impl true
  def handle_call(:stats, _from, state) do
    emotions = Enum.frequencies(Enum.map(state.episodes, & &1.emotion))

    stats = %{
      size: length(state.episodes),
      emotions: emotions,
      avg_importance: avg_importance(state.episodes)
    }

    {:reply, stats, state}
  end

  # Private Functions

  defp prune_episodes(episodes, max) do
    episodes
    |> Enum.sort_by(& &1.importance, :desc)
    |> Enum.take(trunc(max * 0.8))
  end

  defp avg_importance([]), do: 0.0
  defp avg_importance(episodes) do
    Enum.sum(Enum.map(episodes, & &1.importance)) / length(episodes)
  end
end
