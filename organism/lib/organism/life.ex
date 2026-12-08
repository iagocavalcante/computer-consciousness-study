defmodule Organism.Life do
  @moduledoc """
  A living organism as an OTP process.

  Where `Organism.Simulation` plays a life out instantly for the experiment,
  `Life` runs one in real time: a `GenServer` whose only extra ingredient over
  the pure core is a heartbeat timer and mortality. Each `:tick` it advances
  `Organism.Mind.step/2`, updates its held state, and — when the organism dies —
  stops. Under a supervisor this is literally "let it crash" as death: the body
  (supervision tree) observes the organ's end.

  This process is *not* used by the experiment (which stays pure and
  deterministic); it exists so the organism can be observed and, later, embedded
  in a shared world with others.
  """

  use GenServer

  alias Organism.{Being, Metabolism, Mind, World}

  # --- Client API ---

  @doc """
  Start a living organism. Options:

    * `:seed`      — organism/world seed (required for reproducibility)
    * `:profile`   — world profile (default `:hazardous`)
    * `:config`    — organism config overrides (e.g. `%{workspace: :disabled}`)
    * `:tick_ms`   — heartbeat interval in ms (default 100)
    * `:on_tick`   — optional 1-arity fn called with each tick's log map
    * `:name`      — optional process name
  """
  def start_link(opts) do
    {name, opts} = Keyword.pop(opts, :name)
    gen_opts = if name, do: [name: name], else: []
    GenServer.start_link(__MODULE__, opts, gen_opts)
  end

  @doc "Current snapshot: age, drives, position, alive?."
  def snapshot(pid), do: GenServer.call(pid, :snapshot)

  @doc "Whether the organism is still alive."
  def alive?(pid), do: GenServer.call(pid, :alive?)

  # --- Server ---

  @impl true
  def init(opts) do
    seed = Keyword.fetch!(opts, :seed)
    profile = Keyword.get(opts, :profile, :hazardous)
    config = Keyword.get(opts, :config, %{})
    tick_ms = Keyword.get(opts, :tick_ms, 100)
    on_tick = Keyword.get(opts, :on_tick)

    world = World.generate(seed, profile)
    being = Being.new(world, seed, config)

    schedule(tick_ms)

    {:ok, %{being: being, world: world, tick_ms: tick_ms, on_tick: on_tick}}
  end

  @impl true
  def handle_call(:snapshot, _from, state) do
    b = state.being

    snap = %{
      age: b.age,
      pos: b.pos,
      energy: Float.round(b.energy, 2),
      arousal: Float.round(b.arousal, 3),
      novelty_hunger: Float.round(b.novelty_hunger, 3),
      alive: b.alive
    }

    {:reply, snap, state}
  end

  @impl true
  def handle_call(:alive?, _from, state), do: {:reply, state.being.alive, state}

  @impl true
  def handle_info(:tick, state) do
    {being, world, log} = Mind.step(state.being, state.world)
    if state.on_tick, do: state.on_tick.(log)
    state = %{state | being: being, world: world}

    if Metabolism.dead?(being) do
      # Death: stop the process. Under a :transient/:permanent supervisor this
      # is where reincarnation would be triggered.
      {:stop, {:shutdown, :death}, state}
    else
      schedule(state.tick_ms)
      {:noreply, state}
    end
  end

  defp schedule(ms), do: Process.send_after(self(), :tick, ms)
end
