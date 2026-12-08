defmodule OrganismTest do
  use ExUnit.Case, async: false

  test "a spawned organism lives, ages, then dies under the habitat supervisor" do
    tester = self()

    {:ok, pid} =
      Organism.spawn_life(
        seed: 42,
        profile: :hazardous,
        tick_ms: 1,
        on_tick: fn log -> if log.age == 5, do: send(tester, {:reached, log.age}) end
      )

    ref = Process.monitor(pid)

    # It should progress a few ticks...
    assert_receive {:reached, 5}, 2_000
    # ...and eventually die (metabolism is fatal), stopping the process.
    assert_receive {:DOWN, ^ref, :process, ^pid, {:shutdown, :death}}, 10_000
  end
end
