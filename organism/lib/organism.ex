defmodule Organism do
  @moduledoc """
  A code organism: an autonomous, self-maintaining agent that lives in a
  gridworld, built to test whether Global Workspace ignition causally improves
  survival.

  Two ways to bring it to life:

    * **Experiment** (pure, deterministic) — `Organism.Experiment.run/1`, or the
      script `experiments/ignition_ablation.exs`. Plays lives out instantly and
      reports the intact-vs-ablated statistics.

    * **Live process** (real-time) — `Organism.spawn_life/1` starts an
      `Organism.Life` GenServer that ticks on a wall clock, breathes, and dies.

  See `README.md` and `REPLICATION.md` for full usage.
  """

  @doc """
  Spawn a living organism under the habitat supervisor.

  Accepts the same options as `Organism.Life.start_link/1` (`:seed`, `:profile`,
  `:config`, `:tick_ms`, `:on_tick`, `:name`). Returns `{:ok, pid}`.

      {:ok, pid} = Organism.spawn_life(seed: 42, tick_ms: 50)
      Organism.Life.snapshot(pid)
  """
  @spec spawn_life(keyword()) :: DynamicSupervisor.on_start_child()
  def spawn_life(opts) do
    DynamicSupervisor.start_child(Organism.Habitat, {Organism.Life, opts})
  end
end
