defmodule Organism.Simulation do
  @moduledoc """
  Runs one organism's whole life, purely and deterministically.

  Generates a world from `seed` + `profile`, seeds the organism from the same
  `seed`, and steps `Organism.Mind` until the organism dies or `max_ticks` is
  reached. Returns aggregate metrics plus the per-tick log. This same pure runner
  backs both the experiment harness and the tests, so what is measured is exactly
  what is tested.
  """

  alias Organism.{Being, Mind, World}

  @type result :: %{
          lifespan: non_neg_integer(),
          died: boolean(),
          food_eaten: non_neg_integer(),
          hazard_hits: non_neg_integer(),
          ignitions: non_neg_integer(),
          final_energy: float(),
          cells_visited: non_neg_integer(),
          logs: [map()]
        }

  @doc """
  Run a life. Options:

    * `:profile`   — world profile (default `:mixed`)
    * `:config`    — organism config overrides, e.g. `%{workspace: :disabled}`
    * `:max_ticks` — safety cap (default 5000)
    * `:keep_logs` — retain per-tick logs (default true)
  """
  @spec run(integer(), keyword()) :: result()
  def run(seed, opts \\ []) do
    profile = Keyword.get(opts, :profile, :mixed)
    config = Keyword.get(opts, :config, %{})
    max_ticks = Keyword.get(opts, :max_ticks, 5000)
    keep_logs = Keyword.get(opts, :keep_logs, true)

    world = World.generate(seed, profile)
    being = Being.new(world, seed, config)

    loop(being, world, max_ticks, keep_logs, [], %{food: 0, hazard: 0, ignitions: 0})
  end

  defp loop(being, world, remaining, keep_logs, logs, acc) when remaining > 0 do
    {being2, world2, log} = Mind.step(being, world)
    acc = tally(acc, being, being2, log)
    logs = if keep_logs, do: [log | logs], else: logs

    if being2.alive do
      loop(being2, world2, remaining - 1, keep_logs, logs, acc)
    else
      finish(being2, logs, acc, true)
    end
  end

  defp loop(being, _world, 0, _keep_logs, logs, acc) do
    finish(being, logs, acc, false)
  end

  # Detect what happened this tick by comparing before/after state.
  defp tally(acc, before, aft, log) do
    ate? = log.action == :eat and aft.energy > before.energy - before.config.tick_cost
    hit? = aft.energy < before.energy - before.config.tick_cost

    %{
      acc
      | food: acc.food + if(ate?, do: 1, else: 0),
        hazard: acc.hazard + if(hit?, do: 1, else: 0),
        ignitions: acc.ignitions + if(log.ignited, do: 1, else: 0)
    }
  end

  defp finish(being, logs, acc, died) do
    %{
      lifespan: being.age,
      died: died,
      food_eaten: acc.food,
      hazard_hits: acc.hazard,
      ignitions: acc.ignitions,
      final_energy: Float.round(max(being.energy, 0.0), 2),
      cells_visited: MapSet.size(being.visited),
      logs: Enum.reverse(logs)
    }
  end
end
