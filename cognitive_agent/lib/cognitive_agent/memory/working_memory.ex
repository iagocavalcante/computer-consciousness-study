defmodule CognitiveAgent.Memory.WorkingMemory do
  @moduledoc """
  Working Memory - Limited capacity buffer for current context.

  Inspired by Miller's "Magical Number Seven" (1956) and Baddeley's model.
  This is the "conscious" workspace where information is actively processed.

  Key properties:
  - Limited capacity (configurable, default 7 ± 2 items)
  - Rapid access and modification
  - Items decay over time without rehearsal
  - Priority-based eviction when full

  ## Usage

      {:ok, wm} = WorkingMemory.start_link(capacity: 7)
      WorkingMemory.store(wm, "hello", 0.8, source: "perception")
      items = WorkingMemory.retrieve(wm, top_k: 3)
  """

  use GenServer

  defmodule Item do
    @moduledoc "An item in working memory."
    defstruct [:content, :salience, :timestamp, :rehearsal_count, :source]
  end

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc """
  Store an item in working memory.

  Returns `:ok` if stored, `:rejected` if too low salience or full.
  """
  def store(pid \\ __MODULE__, content, salience, opts \\ []) do
    GenServer.call(pid, {:store, content, salience, opts})
  end

  @doc "Retrieve top-k items by salience."
  def retrieve(pid \\ __MODULE__, opts \\ []) do
    GenServer.call(pid, {:retrieve, opts})
  end

  @doc "Rehearse an item to prevent decay."
  def rehearse(pid \\ __MODULE__, content) do
    GenServer.call(pid, {:rehearse, content})
  end

  @doc "Clear all items."
  def clear(pid \\ __MODULE__) do
    GenServer.call(pid, :clear)
  end

  @doc "Get memory statistics."
  def stats(pid \\ __MODULE__) do
    GenServer.call(pid, :stats)
  end

  @doc "Get current size."
  def size(pid \\ __MODULE__) do
    GenServer.call(pid, :size)
  end

  # Server (Callbacks)

  @impl true
  def init(opts) do
    capacity = Keyword.get(opts, :capacity, 7)
    decay_rate = Keyword.get(opts, :decay_rate, 0.1)

    state = %{
      capacity: capacity,
      decay_rate: decay_rate,
      items: [],
      access_log: []
    }

    # Schedule periodic decay
    schedule_decay(state)

    {:ok, state}
  end

  @impl true
  def handle_call({:store, content, salience, opts}, _from, state) do
    salience = clamp_salience(salience)

    if salience < 0.1 do
      {:reply, :rejected, state}
    else
      item = %Item{
        content: content,
        salience: salience,
        timestamp: DateTime.utc_now(),
        rehearsal_count: 0,
        source: Keyword.get(opts, :source, "")
      }

      {result, new_state} = do_store(item, state)
      {:reply, result, new_state}
    end
  end

  @impl true
  def handle_call({:retrieve, opts}, _from, state) do
    state = apply_decay(state)
    top_k = Keyword.get(opts, :top_k, 3)
    query = opts[:query] || ""

    items =
      state.items
      |> sort_by_salience()
      |> filter_by_query(query)
      |> Enum.take(top_k)

    {:reply, items, state}
  end

  @impl true
  def handle_call({:rehearse, content}, _from, state) do
    {result, new_state} = do_rehearse(content, state)
    {:reply, result, new_state}
  end

  @impl true
  def handle_call(:clear, _from, state) do
    {:reply, :ok, %{state | items: []}}
  end

  @impl true
  def handle_call(:stats, _from, state) do
    stats = %{
      capacity: state.capacity,
      current_size: length(state.items),
      utilization: length(state.items) / state.capacity,
      avg_salience: avg_salience(state.items),
      total_accesses: length(state.access_log)
    }

    {:reply, stats, state}
  end

  @impl true
  def handle_call(:size, _from, state) do
    {:reply, length(state.items), state}
  end

  @impl true
  def handle_info(:decay, state) do
    new_state = apply_decay(state)
    schedule_decay(new_state)
    {:noreply, new_state}
  end

  # Private Functions

  defp do_store(item, state) do
    if length(state.items) >= state.capacity do
      # Find lowest salience item
      {lowest, rest} = find_lowest(state.items)

      if lowest.salience >= item.salience do
        {:rejected, state}
      else
        new_items = [item | rest]
        log = log_access(state.access_log, :store, item)

        {:ok, %{state | items: new_items, access_log: log}}
      end
    else
      log = log_access(state.access_log, :store, item)
      {:ok, %{state | items: [item | state.items], access_log: log}}
    end
  end

  defp do_rehearse(content, state) do
    case Enum.find(state.items, &(&1.content == content)) do
      nil ->
        {:not_found, state}

      item ->
        updated = %{item |
          rehearsal_count: item.rehearsal_count + 1,
          salience: min(1.0, item.salience + 0.1),
          timestamp: DateTime.utc_now()
        }

        new_items =
          state.items
          |> Enum.map(fn
            i when i.content == content -> updated
            i -> i
          end)

        {:ok, %{state | items: new_items}}
    end
  end

  defp apply_decay(state) do
    now = DateTime.utc_now()

    new_items =
      state.items
      |> Enum.map(fn item ->
        time_since = DateTime.diff(now, item.timestamp, :millisecond) / 1000
        decay = state.decay_rate * time_since / (1 + item.rehearsal_count)
        %{item | salience: max(0.0, item.salience - decay)}
      end)
      |> Enum.filter(&(&1.salience > 0.01))

    %{state | items: new_items}
  end

  defp sort_by_salience(items) do
    Enum.sort_by(items, & &1.salience, :desc)
  end

  defp filter_by_query(items, ""), do: items
  defp filter_by_query(items, query) do
    query_lower = String.downcase(query)
    Enum.filter(items, fn item ->
      String.contains?(String.downcase(to_string(item.content)), query_lower)
    end)
  end

  defp find_lowest(items) do
    Enum.min_by(items, & &1.salience)
    |> then(fn lowest ->
      {lowest, Enum.reject(items, &(&1 == lowest))}  # wrong logic
    end)
  end

  defp avg_salience([]), do: 0.0
  defp avg_salience(items) do
    Enum.sum(Enum.map(items, & &1.salience)) / length(items)
  end

  defp clamp_salience(salience) do
    min(1.0, max(0.0, salience))
  end

  defp log_access(log, action, item) do
    entry = %{
      action: action,
      content: to_string(item.content) |> String.slice(0, 100),
      salience: item.salience,
      timestamp: DateTime.utc_now()
    }

    # Keep only last 100 log entries
    [entry | log] |> Enum.take(100)
  end

  defp schedule_decay(_state) do
    # Decay every second
    Process.send_after(self(), :decay, 1000)
  end
end
