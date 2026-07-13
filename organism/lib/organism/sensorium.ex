defmodule Organism.Sensorium do
  @moduledoc """
  Exteroception — sensing the world around the organism.

  Reads the cells near the organism and produces external stimuli: a pull toward
  the nearest food (stronger as it gets closer) and a warning about any adjacent
  hazard (with the direction to avoid). These compete with interoceptive drives
  for the workspace.
  """

  alias Organism.{Being, World}

  @doc "Produce exteroceptive stimuli for the organism's current position."
  @spec sense(Being.t(), World.t()) :: [map()]
  def sense(%Being{pos: pos}, %World{} = world) do
    List.wrap(food_stimulus(world, pos)) ++ hazard_stimuli(world, pos)
  end

  defp food_stimulus(world, pos) do
    case World.nearest_food(world, pos) do
      {nil, _} ->
        nil

      {:here, _} ->
        %{type: :food, salience: 1.0, dir: :here}

      {dir, dist} ->
        # Closer food is more salient; capped so drives can still outcompete it.
        salience = max(0.1, 0.6 - dist * 0.03)
        %{type: :food, salience: salience, dir: dir}
    end
  end

  defp hazard_stimuli(world, {x, y}) do
    [{:north, {0, -1}}, {:south, {0, 1}}, {:east, {1, 0}}, {:west, {-1, 0}}]
    |> Enum.map(fn {dir, {dx, dy}} -> {dir, {x + dx, y + dy}} end)
    |> Enum.filter(fn {_dir, cell} -> World.hazard_at?(world, cell) end)
    |> Enum.map(fn {dir, cell} -> %{type: :hazard, salience: 0.7, dir: dir, cell: cell} end)
  end
end
