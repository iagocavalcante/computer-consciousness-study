defmodule Organism.Being do
  @moduledoc """
  The organism's complete state — body and mind in one immutable struct.

  Everything needed to compute the next tick lives here, including the threaded
  PRNG, so a step is a pure function of `{Being, World}`. Nothing reads the wall
  clock or the process dictionary. `Organism.Life` wraps a `Being` in a process
  and supplies only the heartbeat and mortality.

  Drives are the homeostatic variables the organism must keep in range:

    * `energy`         — 0..100, drains every tick, refilled by eating. Zero = death.
    * `arousal`        — 0..1, spikes near hazards, decays otherwise.
    * `novelty_hunger` — 0..1, rises when re-treading known cells (boredom).
  """

  alias Organism.Rng

  @enforce_keys [:pos, :rng, :config]
  defstruct pos: nil,
            energy: 100.0,
            arousal: 0.0,
            novelty_hunger: 0.3,
            working_memory: [],
            visited: nil,
            rng: nil,
            age: 0,
            alive: true,
            config: nil,
            last: %{}

  @type dir :: :north | :south | :east | :west
  @type t :: %__MODULE__{}

  @default_config %{
    # cognition
    workspace: :enabled,
    wm_capacity: 7,
    broadcast_threshold: 0.25,
    # metabolism
    tick_cost: 1.0,
    max_energy: 100.0,
    hazard_damage: 15.0,
    arousal_spike: 0.6,
    arousal_decay: 0.8,
    novelty_gain: 0.04,
    novelty_relief: 0.25
  }

  @doc "Default configuration; override individual keys as needed."
  def default_config, do: @default_config

  @doc """
  Create a fresh organism at the world's start cell, seeded deterministically.

  `config` overrides merge onto `default_config/0`. The `:workspace` key
  (`:enabled` | `:disabled`) is the experiment's ablation switch.
  """
  @spec new(Organism.World.t(), integer(), map()) :: t()
  def new(world, seed, config \\ %{}) do
    %__MODULE__{
      pos: world.start,
      rng: Rng.new(seed),
      visited: MapSet.new([world.start]),
      config: Map.merge(@default_config, config)
    }
  end
end
