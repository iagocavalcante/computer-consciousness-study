defmodule Organism.WorldTest do
  use ExUnit.Case, async: true
  alias Organism.World

  test "same seed and profile produce an identical world" do
    a = World.generate(123, :mixed)
    b = World.generate(123, :mixed)
    assert a == b
  end

  test "different seeds produce different worlds" do
    a = World.generate(1, :mixed)
    b = World.generate(2, :mixed)
    refute a == b
  end

  test "start cell is never food or hazard" do
    w = World.generate(5, :hazardous)
    refute World.hazard_at?(w, w.start)
    assert World.food_at(w, w.start) == nil
  end

  test "food_at returns value then nil after removal" do
    w = World.generate(7, :mixed)
    {pos, value} = Enum.at(w.food, 0)
    assert World.food_at(w, pos) == value
    w2 = World.remove_food(w, pos)
    assert World.food_at(w2, pos) == nil
  end

  test "clamp keeps positions inside the grid" do
    w = World.generate(1, :sparse)
    assert World.clamp(w, {-1, -1}) == {0, 0}
    assert World.clamp(w, {w.width + 5, w.height + 5}) == {w.width - 1, w.height - 1}
  end

  test "nearest_food gives a direction and manhattan distance" do
    w = World.generate(9, :mixed)
    assert {dir, dist} = World.nearest_food(w, w.start)
    assert dir in [:north, :south, :east, :west, :here, nil]
    assert is_integer(dist) or dist == nil
  end

  test "hazardous profile places at least one hazard adjacent to food" do
    w = World.generate(3, :hazardous)

    adjacent? =
      Enum.any?(w.food, fn {food_pos, _} ->
        Enum.any?(World.neighbors(food_pos), &World.hazard_at?(w, &1))
      end)

    assert adjacent?
  end
end
