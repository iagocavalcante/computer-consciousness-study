defmodule CognitiveAgent.Workspace do
  @moduledoc """
  Global Workspace - The "consciousness" of the agent.

  Based on Bernard Baars' Global Workspace Theory (GWT):
  - Multiple specialized unconscious processors compete
  - Winners get broadcast to a global workspace
  - Information in the workspace is "conscious" - available to all modules
  - This enables flexible, novel responses

  Uses Phoenix PubSub for broadcasting to subscribers.

  ## Usage

      {:ok, ws} = Workspace.start_link()
      Workspace.subscribe(ws, :my_module)
      Workspace.submit(ws, "important info", "perception", 0.9)
  """

  use GenServer

  defmodule Content do
    @moduledoc "Content in the global workspace."
    defstruct [:content, :source, :salience, :timestamp, :broadcast_count, :integrated]
  end

  @pubsub CognitiveAgent.PubSub

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc """
  Submit content to compete for workspace entry.

  Returns `:entered` if content entered the workspace, `:rejected` otherwise.
  """
  def submit(pid \\ __MODULE__, content, source, salience) do
    GenServer.call(pid, {:submit, content, source, salience})
  end

  @doc "Subscribe to workspace broadcasts."
  def subscribe(pid \\ __MODULE__, module_name) do
    GenServer.call(pid, {:subscribe, module_name})
  end

  @doc "Integrate multiple conscious contents."
  def integrate(pid \\ __MODULE__, contents) do
    GenServer.call(pid, {:integrate, contents})
  end

  @doc "Get workspace state."
  def state(pid \\ __MODULE__) do
    GenServer.call(pid, :state)
  end

  @doc "Check if anything is conscious."
  def conscious?(pid \\ __MODULE__) do
    GenServer.call(pid, :conscious?)
  end

  @doc "Get all conscious content."
  def conscious_content(pid \\ __MODULE__) do
    GenServer.call(pid, :conscious_content)
  end

  @doc "Clear the workspace."
  def clear(pid \\ __MODULE__) do
    GenServer.call(pid, :clear)
  end

  # Server (Callbacks)

  @impl true
  def init(opts) do
    capacity = Keyword.get(opts, :capacity, 5)
    broadcast_threshold = Keyword.get(opts, :broadcast_threshold, 0.5)

    state = %{
      capacity: capacity,
      broadcast_threshold: broadcast_threshold,
      contents: [],
      subscribers: %{},
      broadcast_history: [],
      workspace_state: :idle
    }

    {:ok, state}
  end

  @impl true
  def handle_call({:submit, content, source, salience}, _from, state) do
    if salience < state.broadcast_threshold do
      {:reply, :rejected, state}
    else
      item = %Content{
        content: content,
        source: source,
        salience: salience,
        timestamp: DateTime.utc_now(),
        broadcast_count: 0,
        integrated: false
      }

      {result, new_state} = do_submit(item, state)
      {:reply, result, new_state}
    end
  end

  @impl true
  def handle_call({:subscribe, module_name}, _from, state) do
    # Subscribe to PubSub topic
    Phoenix.PubSub.subscribe(@pubsub, "workspace:broadcast")

    new_subscribers = Map.put(state.subscribers, module_name, true)
    {:reply, :ok, %{state | subscribers: new_subscribers}}
  end

  @impl true
  def handle_call({:integrate, contents}, _from, state) do
    integrated = %{
      type: :integrated,
      components: Enum.map(contents, &to_string/1),
      timestamp: DateTime.utc_now()
    }

    # Mark contents as integrated
    new_contents =
      Enum.map(state.contents, fn item ->
        if item.content in contents do
          %{item | integrated: true}
        else
          item
        end
      end)

    {:reply, integrated, %{state | contents: new_contents}}
  end

  @impl true
  def handle_call(:state, _from, state) do
    workspace_state = %{
      state: state.workspace_state,
      is_conscious: length(state.contents) > 0,
      content_count: length(state.contents),
      subscribers: Map.keys(state.subscribers),
      contents: Enum.map(state.contents, fn item ->
        %{
          content: to_string(item.content) |> String.slice(0, 100),
          source: item.source,
          salience: item.salience,
          integrated: item.integrated
        }
      end)
    }

    {:reply, workspace_state, state}
  end

  @impl true
  def handle_call(:conscious?, _from, state) do
    {:reply, length(state.contents) > 0, state}
  end

  @impl true
  def handle_call(:conscious_content, _from, state) do
    {:reply, state.contents, state}
  end

  @impl true
  def handle_call(:clear, _from, state) do
    {:reply, :ok, %{state | contents: [], workspace_state: :idle}}
  end

  @impl true
  def handle_info({:workspace_broadcast, _data}, state) do
    # Ignore broadcast messages received by the workspace itself
    {:noreply, state}
  end

  # Private Functions

  defp do_submit(item, state) do
    if length(state.contents) >= state.capacity do
      {lowest, rest} = find_lowest(state.contents)

      if lowest.salience >= item.salience do
        {:rejected, state}
      else
        new_contents = [item | rest]
        new_state = %{state | contents: new_contents, workspace_state: :processing}
        broadcast(item, new_state)
      end
    else
      new_contents = [item | state.contents]
      new_state = %{state | contents: new_contents, workspace_state: :processing}
      broadcast(item, new_state)
    end
  end

  defp broadcast(item, state) do
    updated_item = %{item | broadcast_count: item.broadcast_count + 1}

    # Broadcast via PubSub
    Phoenix.PubSub.broadcast(
      @pubsub,
      "workspace:broadcast",
      {:workspace_broadcast, %{
        content: item.content,
        source: item.source,
        salience: item.salience
      }}
    )

    history_entry = %{
      content: to_string(item.content) |> String.slice(0, 100),
      source: item.source,
      salience: item.salience,
      timestamp: DateTime.utc_now()
    }

    new_history = [history_entry | state.broadcast_history] |> Enum.take(100)
    new_contents = Enum.map(state.contents, fn
      c when c.content == item.content -> updated_item
      c -> c
    end)

    {:entered, %{state |
      contents: new_contents,
      broadcast_history: new_history,
      workspace_state: :broadcasting
    }}
  end

  defp find_lowest(contents) do
    lowest = Enum.min_by(contents, & &1.salience)
    rest = Enum.reject(contents, &(&1 == lowest))
    {lowest, rest}
  end
end
