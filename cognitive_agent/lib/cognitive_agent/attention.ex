defmodule CognitiveAgent.Attention do
  @moduledoc """
  Attention Mechanism - Salience-based attention allocation.

  Models how the brain selects what to focus on from the flood of
  sensory input. Based on:
  - Treisman's Feature Integration Theory
  - Posner's attention networks (alerting, orienting, executive)
  - Koch & Ullman's saliency maps

  Key properties:
  - Selective: Focus on subset of available information
  - Limited capacity: Can only attend to few things at once
  - Involuntary capture: Salient stimuli grab attention
  - Voluntary control: Can direct attention intentionally

  ## Usage

      {:ok, attn} = Attention.start_link(focus_capacity: 3)
      Attention.attend_bottom_up(attn, "loud noise", 0.9)
      Attention.attend_top_down(attn, "important task", 0.8)
      focus = Attention.primary_focus(attn)
  """

  use GenServer

  defmodule Focus do
    @moduledoc "What attention is currently focused on."
    defstruct [:content, :salience, :attention_type, :source, :timestamp, :duration]
  end

  # @attention_types [:alerting, :orienting, :executive]

  # Client API

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  @doc """
  Process a stimulus through bottom-up (involuntary) attention.

  Returns `:captured` if the stimulus captures attention, `:ignored` otherwise.
  """
  def attend_bottom_up(pid \\ __MODULE__, stimulus, salience) do
    GenServer.call(pid, {:attend_bottom_up, stimulus, salience})
  end

  @doc """
  Voluntarily direct attention to something.

  Returns `:focused` if successful, `:competed_out` otherwise.
  """
  def attend_top_down(pid \\ __MODULE__, target, salience, opts \\ []) do
    GenServer.call(pid, {:attend_top_down, target, salience, opts})
  end

  @doc "Disengage attention from something."
  def disengage(pid \\ __MODULE__, content) do
    GenServer.call(pid, {:disengage, content})
  end

  @doc "Get the primary (highest salience) focus."
  def primary_focus(pid \\ __MODULE__) do
    GenServer.call(pid, :primary_focus)
  end

  @doc "Get all current focuses."
  def current_focuses(pid \\ __MODULE__) do
    GenServer.call(pid, :current_focuses)
  end

  @doc "Get attention state for metacognition."
  def state(pid \\ __MODULE__) do
    GenServer.call(pid, :state)
  end

  # Server (Callbacks)

  @impl true
  def init(opts) do
    focus_capacity = Keyword.get(opts, :focus_capacity, 3)
    decay_rate = Keyword.get(opts, :decay_rate, 0.05)

    state = %{
      focus_capacity: focus_capacity,
      decay_rate: decay_rate,
      current_focus: [],
      inhibition_map: %{},
      attention_log: []
    }

    # Schedule periodic decay
    schedule_decay()

    {:ok, state}
  end

  @impl true
  def handle_call({:attend_bottom_up, stimulus, salience}, _from, state) do
    salience = clamp_salience(salience)

    # Apply inhibition of return
    stimulus_key = to_string(stimulus) |> String.slice(0, 50)
    inhibition = Map.get(state.inhibition_map, stimulus_key, 0.0)
    effective_salience = max(0.0, salience - inhibition)

    if effective_salience < 0.2 do
      {:reply, :ignored, state}
    else
      {result, new_state} = try_focus(
        stimulus, effective_salience, :alerting, "bottom_up", state
      )
      {:reply, result, new_state}
    end
  end

  @impl true
  def handle_call({:attend_top_down, target, salience, opts}, _from, state) do
    salience = clamp_salience(salience)
    source = Keyword.get(opts, :source, "top_down")

    {result, new_state} = try_focus(
      target, salience, :executive, source, state
    )

    {:reply, result, new_state}
  end

  @impl true
  def handle_call({:disengage, content}, _from, state) do
    new_focus = Enum.reject(state.current_focus, &(&1.content == content))

    # Add inhibition
    key = to_string(content) |> String.slice(0, 50)
    new_inhibition = Map.put(state.inhibition_map, key, 0.5)

    new_state = %{state |
      current_focus: new_focus,
      inhibition_map: new_inhibition
    }

    {:reply, :ok, new_state}
  end

  @impl true
  def handle_call(:primary_focus, _from, state) do
    state = apply_decay(state)

    primary =
      state.current_focus
      |> Enum.sort_by(& &1.salience, :desc)
      |> List.first()

    {:reply, primary, state}
  end

  @impl true
  def handle_call(:current_focuses, _from, state) do
    state = apply_decay(state)
    {:reply, state.current_focus, state}
  end

  @impl true
  def handle_call(:state, _from, state) do
    state = apply_decay(state)

    attention_state = %{
      focus_count: length(state.current_focus),
      focus_capacity: state.focus_capacity,
      primary: case state.current_focus do
        [first | _] -> to_string(first.content) |> String.slice(0, 50)
        _ -> nil
      end,
      focuses: Enum.map(state.current_focus, fn f ->
        %{
          content: to_string(f.content) |> String.slice(0, 50),
          salience: f.salience,
          type: f.attention_type
        }
      end)
    }

    {:reply, attention_state, state}
  end

  @impl true
  def handle_info(:decay, state) do
    new_state = apply_decay(state)
    schedule_decay()
    {:noreply, new_state}
  end

  # Private Functions

  defp try_focus(content, salience, attention_type, source, state) do
    # Check if already focused
    case Enum.find(state.current_focus, &(&1.content == content)) do
      nil ->
        # If at capacity, compete with lowest
        if length(state.current_focus) >= state.focus_capacity do
          {lowest, rest} = find_lowest(state.current_focus)

          if lowest.salience >= salience do
            {:competed_out, state}
          else
            focus = create_focus(content, salience, attention_type, source)
            new_state = %{state | current_focus: [focus | rest]}
            log = log_attention(state.attention_log, focus)
            {:focused, %{new_state | attention_log: log}}
          end
        else
          focus = create_focus(content, salience, attention_type, source)
          new_state = %{state | current_focus: [focus | state.current_focus]}
          log = log_attention(state.attention_log, focus)
          {:focused, %{new_state | attention_log: log}}
        end

      existing ->
        # Update salience
        updated = %{existing | salience: max(existing.salience, salience)}
        new_focus = Enum.map(state.current_focus, fn
          f when f.content == content -> updated
          f -> f
        end)
        {:focused, %{state | current_focus: new_focus}}
    end
  end

  defp create_focus(content, salience, attention_type, source) do
    %Focus{
      content: content,
      salience: salience,
      attention_type: attention_type,
      source: source,
      timestamp: DateTime.utc_now(),
      duration: 0.0
    }
  end

  defp find_lowest(focuses) do
    lowest = Enum.min_by(focuses, & &1.salience)
    rest = Enum.reject(focuses, &(&1 == lowest))
    {lowest, rest}
  end

  defp apply_decay(state) do
    now = DateTime.utc_now()

    new_focus =
      state.current_focus
      |> Enum.map(fn focus ->
        duration = DateTime.diff(now, focus.timestamp, :millisecond) / 1000
        new_salience = max(0.0, focus.salience - state.decay_rate)
        %{focus | duration: duration, salience: new_salience}
      end)
      |> Enum.filter(&(&1.salience > 0.3))

    %{state | current_focus: new_focus}
  end

  defp clamp_salience(salience) do
    min(1.0, max(0.0, salience))
  end

  defp log_attention(log, focus) do
    entry = %{
      content: to_string(focus.content) |> String.slice(0, 100),
      salience: focus.salience,
      type: focus.attention_type,
      timestamp: DateTime.utc_now()
    }

    [entry | log] |> Enum.take(100)
  end

  defp schedule_decay() do
    Process.send_after(self(), :decay, 500)
  end
end
