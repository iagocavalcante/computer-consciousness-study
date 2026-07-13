defmodule Organism.Motor do
  @moduledoc """
  The motor system — turns the conscious broadcast into a single action.

  This is where Global Workspace integration earns (or fails to earn) its keep.
  The Motor acts on whatever the workspace makes available:

    * **Intact** (`workspace: :enabled`) — the broadcast is the full conscious
      ensemble, so even when *hunger* is the focus, the co-active *food* percept
      supplies a direction and the co-active/remembered *hazard* cells supply an
      avoidance set. Hunger and danger are integrated in one decision.

    * **Ablated** (`workspace: :disabled`) — only the single attentional winner is
      available. If hunger wins, the Motor knows it is hungry but not which way
      food lies, and holds no memory of hazards. Specialists cannot cooperate.

  The difference is not hand-tuned per condition: both run the same `decide/3`.
  The asymmetry comes entirely from how much the workspace put on the table.
  """

  alias Organism.{Being, WorkingMemory, World}

  @dirs [:north, :south, :east, :west]

  @type action :: :eat | :rest | {:move, Being.dir()}

  @doc "Choose an action. Returns `{action, being}` with the PRNG advanced."
  @spec decide(Organism.Workspace.broadcast(), Being.t(), World.t()) :: {action(), Being.t()}
  def decide(broadcast, %Being{} = being, %World{} = world) do
    cond do
      World.food_at(world, being.pos) != nil ->
        {:eat, being}

      broadcast.focus == nil ->
        {:rest, being}

      true ->
        avoid = avoid_cells(broadcast, being)

        case intent(broadcast.focus.type) do
          :flee -> flee(being, world, avoid)
          :forage -> forage(broadcast, being, world, avoid)
          :explore -> explore(being, world, avoid)
        end
    end
  end

  defp intent(:fear), do: :flee
  defp intent(:hazard), do: :flee
  defp intent(:hunger), do: :forage
  defp intent(:food), do: :forage
  defp intent(:boredom), do: :explore
  defp intent(_), do: :explore

  # Hazard cells the Motor is aware of: those consciously present this tick, plus
  # (intact only) those held in working memory from previous ticks.
  defp avoid_cells(broadcast, being) do
    conscious =
      broadcast.conscious
      |> Enum.filter(&(&1.type == :hazard and Map.has_key?(&1, :cell)))
      |> Enum.map(& &1.cell)
      |> MapSet.new()

    MapSet.union(conscious, WorkingMemory.hazard_cells(being))
  end

  # Move toward known food, routing around hazards. Falls back to exploration
  # when no food direction is available (the ablated organism's common plight
  # when hunger wins without the food percept being broadcast alongside it).
  defp forage(broadcast, being, world, avoid) do
    case food_dir(broadcast) do
      nil ->
        explore(being, world, avoid)

      dir ->
        preferred = [dir | perpendiculars(dir)] ++ [opposite(dir)]
        move_safely(being, world, preferred, avoid)
    end
  end

  defp flee(being, world, avoid) do
    # Prefer the neighbor that maximizes distance from the nearest avoided cell.
    ranked =
      @dirs
      |> Enum.filter(&(target(world, being, &1) != being.pos))
      |> Enum.sort_by(&(-min_dist(target(world, being, &1), avoid)))

    move_safely(being, world, ranked, avoid)
  end

  defp explore(being, world, avoid) do
    unvisited =
      @dirs
      |> Enum.filter(fn d ->
        cell = target(world, being, d)
        cell != being.pos and not MapSet.member?(being.visited, cell)
      end)

    preferred = if unvisited == [], do: @dirs, else: unvisited
    move_safely(being, world, preferred, avoid)
  end

  # Take the first preferred direction whose target cell is not an avoided
  # hazard. If several remain tied at the front with equal preference, the PRNG
  # breaks the tie. If every option is a hazard, rest rather than self-harm.
  defp move_safely(being, world, preferred, avoid) do
    safe = Enum.filter(preferred, &(not MapSet.member?(avoid, target(world, being, &1))))

    case safe do
      [] ->
        {:rest, being}

      [only] ->
        {{:move, only}, being}

      [first | _] = list ->
        # Keep priority order but break exact-first ties deterministically.
        top = Enum.filter(list, &(&1 == first))

        if length(top) > 1 do
          {choice, rng} = Organism.Rng.choose(being.rng, top)
          {{:move, choice}, %{being | rng: rng}}
        else
          {{:move, first}, being}
        end
    end
  end

  defp food_dir(%{conscious: conscious}) do
    conscious
    |> Enum.filter(&(&1.type == :food and &1.dir in @dirs))
    |> case do
      [] -> nil
      [%{dir: d} | _] -> d
    end
  end

  defp target(world, being, dir), do: World.step(world, being.pos, dir)

  defp min_dist({x, y}, avoid) do
    if MapSet.size(avoid) == 0 do
      999
    else
      avoid
      |> Enum.map(fn {ax, ay} -> abs(ax - x) + abs(ay - y) end)
      |> Enum.min()
    end
  end

  defp perpendiculars(:north), do: [:east, :west]
  defp perpendiculars(:south), do: [:east, :west]
  defp perpendiculars(:east), do: [:north, :south]
  defp perpendiculars(:west), do: [:north, :south]

  defp opposite(:north), do: :south
  defp opposite(:south), do: :north
  defp opposite(:east), do: :west
  defp opposite(:west), do: :east
end
