defmodule Organism.MetabolismTest do
  use ExUnit.Case, async: true
  alias Organism.{Being, Metabolism, World}

  defp fresh do
    world = World.generate(1, :sparse)
    Being.new(world, 1)
  end

  test "drain removes exactly one tick_cost of energy and ages the organism" do
    b = fresh()
    b2 = Metabolism.drain(b)
    assert b2.energy == b.energy - b.config.tick_cost
    assert b2.age == b.age + 1
  end

  test "drain decays arousal toward zero" do
    b = %{fresh() | arousal: 1.0}
    b2 = Metabolism.drain(b)
    assert b2.arousal < 1.0
  end

  test "eating restores energy but never above max" do
    b = %{fresh() | energy: 90.0}
    b2 = Metabolism.resolve(b, %{new_pos: {0, 0}, ate: 30, hazard: false, fresh: true})
    assert b2.energy == 100.0
  end

  test "stepping on a hazard subtracts damage" do
    b = %{fresh() | energy: 50.0}
    b2 = Metabolism.resolve(b, %{new_pos: {0, 0}, ate: nil, hazard: true, fresh: false})
    assert b2.energy == 50.0 - b.config.hazard_damage
  end

  test "visiting a fresh cell relieves boredom, re-treading raises it" do
    b = %{fresh() | novelty_hunger: 0.5}
    relieved = Metabolism.resolve(b, %{new_pos: {1, 1}, ate: nil, hazard: false, fresh: true})
    bored = Metabolism.resolve(b, %{new_pos: {1, 1}, ate: nil, hazard: false, fresh: false})
    assert relieved.novelty_hunger < 0.5
    assert bored.novelty_hunger > 0.5
  end

  test "dead? is true only at or below zero energy" do
    b = fresh()
    refute Metabolism.dead?(%{b | energy: 0.1})
    assert Metabolism.dead?(%{b | energy: 0.0})
    assert Metabolism.dead?(%{b | energy: -5.0})
  end
end
