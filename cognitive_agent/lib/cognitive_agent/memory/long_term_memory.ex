defmodule CognitiveAgent.Memory.LongTermMemory do
  @moduledoc """
  Long-Term Memory - Persistent storage with semantic retrieval.

  Models declarative memory (facts, knowledge) using embeddings
  for semantic search. Supports both keyword and embedding-based retrieval.

  Key properties:
  - Large capacity (limited by storage)
  - Slower access than working memory
  - Semantic retrieval (by meaning, not just keywords)
  - Consolidation from working memory

  ## Usage

      {:ok, ltm} = LongTermMemory.start_link()

      # Store with optional embedding
      {:ok, id} = LongTermMemory.store(ltm, "Elixir is functional", embedding: [0.1, 0.2, ...])

      # Retrieve by semantic similarity
      results = LongTermMemory.retrieve(ltm, "programming languages", use_embeddings: true)
  """

  use GenServer

  defmodule Item do
    @moduledoc "An item in long-term memory."
    defstruct [:id, :content, :embedding, :category, :strength, :access_count,
               :created_at, :last_accessed, :metadata]
  end

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc """
  Store an item in long-term memory.

  Options:
  - :category - Category of the memory (default: "general")
  - :metadata - Additional metadata map
  - :embedding - Pre-computed embedding vector
  """
  def store(pid \\ __MODULE__, content, opts \\ []) do
    GenServer.call(pid, {:store, content, opts})
  end

  @doc """
  Retrieve items by keyword or embedding similarity.

  Options:
  - :top_k - Number of results (default: 5)
  - :category - Filter by category
  - :embedding - Query embedding for semantic search
  - :use_embeddings - Try to compute embedding for query (requires LLM config)
  """
  def retrieve(pid \\ __MODULE__, query, opts \\ []) do
    GenServer.call(pid, {:retrieve, query, opts})
  end

  @doc "Consolidate from working memory."
  def consolidate(pid \\ __MODULE__, content, opts \\ []) do
    GenServer.call(pid, {:consolidate, content, opts})
  end

  @doc "Strengthen a memory."
  def strengthen(pid \\ __MODULE__, item_id, amount \\ 0.1) do
    GenServer.call(pid, {:strengthen, item_id, amount})
  end

  @doc "Get memory statistics."
  def stats(pid \\ __MODULE__) do
    GenServer.call(pid, :stats)
  end

  # Server (Callbacks)

  @impl true
  def init(_opts) do
    state = %{
      items: %{},
      counter: 0
    }

    {:ok, state}
  end

  @impl true
  def handle_call({:store, content, opts}, _from, state) do
    item_id = "ltm_#{state.counter}"

    item = %Item{
      id: item_id,
      content: content,
      embedding: Keyword.get(opts, :embedding),
      category: Keyword.get(opts, :category, "general"),
      strength: 1.0,
      access_count: 0,
      created_at: DateTime.utc_now(),
      last_accessed: DateTime.utc_now(),
      metadata: Keyword.get(opts, :metadata, %{})
    }

    new_items = Map.put(state.items, item_id, item)
    new_state = %{state | items: new_items, counter: state.counter + 1}

    {:reply, {:ok, item_id}, new_state}
  end

  @impl true
  def handle_call({:retrieve, query, opts}, _from, state) do
    top_k = Keyword.get(opts, :top_k, 5)
    category = Keyword.get(opts, :category)
    query_embedding = Keyword.get(opts, :embedding)

    results =
      if query_embedding do
        # Semantic search using embeddings
        retrieve_by_embedding(state.items, query_embedding, top_k, category)
      else
        # Keyword search
        retrieve_by_keyword(state.items, query, top_k, category)
      end

    # Update access metadata
    new_items =
      Enum.reduce(results, state.items, fn item, acc ->
        updated = %{item |
          access_count: item.access_count + 1,
          last_accessed: DateTime.utc_now(),
          strength: min(1.0, item.strength + 0.05)
        }
        Map.put(acc, item.id, updated)
      end)

    {:reply, results, %{state | items: new_items}}
  end

  @impl true
  def handle_call({:consolidate, content, opts}, _from, state) do
    item_id = "ltm_#{state.counter}"

    item = %Item{
      id: item_id,
      content: content,
      embedding: Keyword.get(opts, :embedding),
      category: Keyword.get(opts, :category, "general"),
      strength: 0.8,
      access_count: 0,
      created_at: DateTime.utc_now(),
      last_accessed: DateTime.utc_now(),
      metadata: Keyword.get(opts, :metadata, %{})
    }

    new_items = Map.put(state.items, item_id, item)
    new_state = %{state | items: new_items, counter: state.counter + 1}

    {:reply, {:ok, item_id}, new_state}
  end

  @impl true
  def handle_call({:strengthen, item_id, amount}, _from, state) do
    case Map.get(state.items, item_id) do
      nil ->
        {:reply, :not_found, state}

      item ->
        updated = %{item | strength: min(1.0, item.strength + amount)}
        new_items = Map.put(state.items, item_id, updated)
        {:reply, :ok, %{state | items: new_items}}
    end
  end

  @impl true
  def handle_call(:stats, _from, state) do
    items = Map.values(state.items)
    categories = Enum.frequencies(Enum.map(items, & &1.category))
    with_embeddings = Enum.count(items, &(&1.embedding != nil))

    stats = %{
      size: map_size(state.items),
      categories: categories,
      avg_strength: avg_strength(items),
      with_embeddings: with_embeddings
    }

    {:reply, stats, state}
  end

  # Private Functions

  defp retrieve_by_embedding(items, query_embedding, top_k, category) do
    items
    |> Map.values()
    |> Enum.filter(fn item ->
      (category == nil or item.category == category) and
        item.embedding != nil
    end)
    |> Enum.map(fn item ->
      similarity = cosine_similarity(query_embedding, item.embedding)
      score = similarity * item.strength
      {score, item}
    end)
    |> Enum.sort_by(fn {score, _} -> score end, :desc)
    |> Enum.take(top_k)
    |> Enum.map(fn {_, item} -> item end)
  end

  defp retrieve_by_keyword(items, query, top_k, category) do
    query_lower = String.downcase(query)

    items
    |> Map.values()
    |> Enum.filter(fn item ->
      (category == nil or item.category == category) and
        String.contains?(String.downcase(to_string(item.content)), query_lower)
    end)
    |> Enum.sort_by(& &1.strength, :desc)
    |> Enum.take(top_k)
  end

  defp cosine_similarity(a, b) when is_list(a) and is_list(b) do
    if length(a) != length(b) do
      0.0
    else
      dot = Enum.zip(a, b) |> Enum.reduce(0, fn {x, y}, acc -> acc + x * y end)
      norm_a = :math.sqrt(Enum.reduce(a, 0, fn x, acc -> acc + x * x end))
      norm_b = :math.sqrt(Enum.reduce(b, 0, fn x, acc -> acc + x * x end))

      if norm_a == 0 or norm_b == 0 do
        0.0
      else
        dot / (norm_a * norm_b)
      end
    end
  end

  defp cosine_similarity(_, _), do: 0.0

  defp avg_strength([]), do: 0.0
  defp avg_strength(items) do
    Enum.sum(Enum.map(items, & &1.strength)) / length(items)
  end
end
