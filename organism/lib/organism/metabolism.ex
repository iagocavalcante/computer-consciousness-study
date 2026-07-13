defmodule Organism.Metabolism do
  @moduledoc """
  The metabolism: the rules that make the organism mortal.

  `drain/1` is applied at the start of every tick — doing nothing is fatal.
  `resolve/2` folds the environmental effects of the tick's action back into the
  drives (eating restores energy, stepping onto a hazard damages, exploring
  fresh cells relieves boredom). `dead?/1` is the death predicate.

  All functions are pure and operate only on the `Being` struct and a plain
  effects map, so the whole metabolic model is unit-testable without any timing.
  """

  alias Organism.Being

  @doc "Apply one tick of baseline energy drain and passive arousal decay."
  @spec drain(Being.t()) :: Being.t()
  def drain(%Being{config: c} = being) do
    %{
      being
      | energy: being.energy - c.tick_cost,
        arousal: being.arousal * c.arousal_decay,
        age: being.age + 1
    }
  end

  @doc """
  Fold the effects of an action back into the drives.

  `effects` keys:
    * `:new_pos`  — position after the action
    * `:ate`      — energy value gained (or nil)
    * `:hazard`   — true if the new cell is a hazard
    * `:fresh`    — true if the new cell had not been visited before
  """
  @spec resolve(Being.t(), map()) :: Being.t()
  def resolve(%Being{config: c} = being, effects) do
    energy =
      being.energy
      |> add_food(effects[:ate])
      |> subtract_hazard(effects[:hazard], c.hazard_damage)
      |> clamp(0.0, c.max_energy)

    arousal =
      if effects[:hazard], do: min(1.0, being.arousal + c.arousal_spike), else: being.arousal

    novelty_hunger =
      if effects[:fresh],
        do: max(0.0, being.novelty_hunger - c.novelty_relief),
        else: min(1.0, being.novelty_hunger + c.novelty_gain)

    visited = MapSet.put(being.visited, effects[:new_pos])

    %{
      being
      | pos: effects[:new_pos],
        energy: energy,
        arousal: arousal,
        novelty_hunger: novelty_hunger,
        visited: visited
    }
  end

  @doc "Whether the organism has died (energy exhausted)."
  @spec dead?(Being.t()) :: boolean()
  def dead?(%Being{energy: e}), do: e <= 0.0

  defp add_food(energy, nil), do: energy
  defp add_food(energy, value), do: energy + value

  defp subtract_hazard(energy, true, damage), do: energy - damage
  defp subtract_hazard(energy, _falsey, _damage), do: energy

  defp clamp(v, lo, hi), do: v |> max(lo) |> min(hi)
end
