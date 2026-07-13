defmodule Organism.MindTest do
  use ExUnit.Case, async: true
  alias Organism.Simulation

  test "a run is byte-for-byte reproducible from its seed" do
    a = Simulation.run(42, profile: :hazardous)
    b = Simulation.run(42, profile: :hazardous)
    assert a.logs == b.logs
    assert a.lifespan == b.lifespan
  end

  test "different seeds generally diverge" do
    a = Simulation.run(1, profile: :mixed)
    b = Simulation.run(2, profile: :mixed)
    refute a.logs == b.logs
  end

  test "an organism eventually dies (metabolism is fatal)" do
    result = Simulation.run(7, profile: :sparse, max_ticks: 5000)
    assert result.died
    assert result.lifespan > 0
    assert result.final_energy == 0.0
  end

  test "both intact and ablated organisms produce valid, finite runs" do
    intact = Simulation.run(3, profile: :hazardous, config: %{workspace: :enabled})
    ablated = Simulation.run(3, profile: :hazardous, config: %{workspace: :disabled})

    assert intact.lifespan > 0
    assert ablated.lifespan > 0
    # Intact should ignite; ablated never does (that's the ablation).
    assert intact.ignitions > 0
    assert ablated.ignitions == 0
  end

  test "with no food, lifespan equals the pure starvation baseline" do
    # 100 starting energy / 1.0 tick_cost = 100 ticks, exactly, if it never eats.
    world = %{Organism.World.generate(1, :sparse) | food: %{}}
    being = Organism.Being.new(world, 1)
    lifespan = run_to_death(being, world, 0)
    assert lifespan == 100
  end

  test "foraging in a food world beats the starvation baseline" do
    fed = Simulation.run(1, profile: :mixed, max_ticks: 5000)
    assert fed.food_eaten > 0
    assert fed.lifespan > 100
  end

  defp run_to_death(being, world, ticks) do
    {being2, world2, _log} = Organism.Mind.step(being, world)
    if being2.alive, do: run_to_death(being2, world2, ticks + 1), else: being2.age
  end
end
