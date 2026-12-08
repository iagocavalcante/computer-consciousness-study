defmodule Organism.FormalCrosscheckTest do
  @moduledoc """
  Differential cross-check between the Elixir implementation (`Organism`) and
  the machine-verified Lean 4 specification (`../formal`).

  1. Pipes real simulation ticks across `:sparse`, `:mixed`, and `:hazardous`
     worlds (both `:enabled` and `:disabled`) into the compiled Lean binary
     `formal/.lake/build/bin/organism-oracle` and asserts 100% tick-by-tick
     agreement on `ignited`, `conscious_size`, `working_memory`, and `action`.
  2. Reproduces in Elixir the two constructive witnesses proved in
     `formal/OrganismFormal/Proofs.lean`:
     - `ablated_steps_into_known_hazard_while_intact_avoids`
     - `hazard_free_divergence_witness`
  """

  use ExUnit.Case, async: true

  alias Organism.{
    Attention,
    Being,
    Interoception,
    Metabolism,
    Mind,
    Motor,
    Sensorium,
    WorkingMemory,
    Workspace,
    World
  }

  @oracle_path Path.expand("../../../formal/.lake/build/bin/organism-oracle", __DIR__)
  @scale 1_000_000_000_000

  test "Elixir matches the Lean 4 verified oracle on every tick across profiles and modes" do
    assert File.exists?(@oracle_path),
           "Lean oracle binary not found at #{@oracle_path}. Run `lake build` in `formal/`."

    cases =
      for profile <- [:sparse, :mixed, :hazardous],
          mode <- [:enabled, :disabled],
          seed <- [1, 7, 42] do
        {profile, mode, seed}
      end

    {lines, expected} =
      Enum.reduce(cases, {[], []}, fn {profile, mode, seed}, {acc_lines, acc_exp} ->
        {run_lines, run_exp} = collect_run_ticks(seed, profile, mode, 80)
        {acc_lines ++ run_lines, acc_exp ++ run_exp}
      end)

    # Verify we checked a substantial number of live ticks (> 1,000).
    assert length(lines) > 1_000

    lean_outputs = run_lean_oracle(lines)
    assert length(lean_outputs) == length(expected)

    Enum.zip([expected, lean_outputs, Stream.iterate(1, &(&1 + 1))])
    |> Enum.each(fn {{meta, exp}, got, idx} ->
      assert got == exp,
             "Mismatch on tick ##{idx} (#{inspect(meta)}):\n  Elixir: #{exp}\n  Lean:   #{got}"
    end)
  end

  test "reproduces Lean theorem ablated_steps_into_known_hazard_while_intact_avoids in Elixir" do
    # Matches `ablated_steps_into_known_hazard_while_intact_avoids` in Proofs.lean:
    # Pos (5, 5), hazard directly north at (5, 4), food further north at (5, 2),
    # low energy (20.0 -> hunger salience 0.8 > hazard 0.7 > food ~0.51).
    world = %World{
      width: 20,
      height: 20,
      start: {5, 5},
      food: %{{5, 2} => 30},
      hazards: MapSet.new([{5, 4}]),
      profile: :hazardous
    }

    intact = %{Being.new(world, 1, %{workspace: :enabled}) | energy: 21.0}
    ablated = %{Being.new(world, 1, %{workspace: :disabled}) | energy: 21.0}

    {intact2, _w1, log_intact} = Mind.step(intact, world)
    {ablated2, _w2, log_ablated} = Mind.step(ablated, world)

    assert log_intact.focus == :hunger
    assert log_ablated.focus == :hunger
    assert log_intact.ignited == true
    assert log_ablated.ignited == false

    # Intact integrates hunger + food + hazard and routes east safely.
    assert log_intact.action == :east
    assert intact2.pos == {6, 5}
    assert intact2.energy == 20.0

    # Ablated loses the hazard & food signals and steps straight north into the hazard!
    assert log_ablated.action == :north
    assert ablated2.pos == {5, 4}
    assert ablated2.energy == 5.0
  end

  test "reproduces Lean theorem hazard_free_divergence_witness in Elixir" do
    # Matches `hazard_free_divergence_witness` in Proofs.lean:
    # Completely hazard-free world! Pos (10, 10), food 10 cells east at (20-1 -> 19, 10, dist 9,
    # salience 0.6 - 9*0.03 = 0.33 >= 0.25), energy 21.0 -> after drain 20.0 -> hunger 0.8.
    world = %World{
      width: 20,
      height: 20,
      start: {10, 10},
      food: %{{19, 10} => 30},
      hazards: MapSet.new(),
      profile: :sparse
    }

    intact = %{Being.new(world, 1, %{workspace: :enabled}) | energy: 21.0}
    ablated = %{Being.new(world, 1, %{workspace: :disabled}) | energy: 21.0}

    {intact2, _w1, log_intact} = Mind.step(intact, world)
    {ablated2, _w2, log_ablated} = Mind.step(ablated, world)

    assert MapSet.size(world.hazards) == 0
    assert log_intact.focus == :hunger
    assert log_ablated.focus == :hunger

    # Even with ZERO hazards, intact forages east toward food while ablated blindly explores north!
    assert log_intact.action == :east
    assert log_ablated.action == :north
    assert intact2.pos == {11, 10}
    assert ablated2.pos == {10, 9}
  end

  # --- Helpers ---

  defp collect_run_ticks(seed, profile, mode, max_ticks) do
    world = World.generate(seed, profile)
    being = Being.new(world, seed, %{workspace: mode})
    do_collect(being, world, profile, mode, seed, max_ticks, [], [])
  end

  defp do_collect(_being, _world, _profile, _mode, _seed, 0, lines, exp) do
    {Enum.reverse(lines), Enum.reverse(exp)}
  end

  defp do_collect(being, world, profile, mode, seed, remaining, lines, exp) do
    drained = Metabolism.drain(being)

    if Metabolism.dead?(drained) do
      {Enum.reverse(lines), Enum.reverse(exp)}
    else
      stimuli = Interoception.sense(drained) ++ Sensorium.sense(drained, world)
      {winner, rng} = Attention.compete(stimuli, drained.rng)
      after_attn = %{drained | rng: rng}

      broadcast = Workspace.broadcast(stimuli, winner, after_attn)
      after_wm = WorkingMemory.update(after_attn, broadcast)
      {action, _after_motor} = Motor.decide(broadcast, after_wm, world)

      line = encode_tick(after_attn, world, stimuli, winner)

      expected =
        Enum.join(
          [
            to_string(broadcast.ignited),
            Integer.to_string(length(broadcast.conscious)),
            format_pos_list(Enum.map(after_wm.working_memory, & &1.cell)),
            format_action(action)
          ],
          "\t"
        )

      {next_being, next_world, _log} = Mind.step(being, world)
      meta = %{profile: profile, mode: mode, seed: seed, age: drained.age}

      if next_being.alive do
        do_collect(
          next_being,
          next_world,
          profile,
          mode,
          seed,
          remaining - 1,
          [line | lines],
          [{meta, expected} | exp]
        )
      else
        {Enum.reverse([line | lines]), Enum.reverse([{meta, expected} | exp])}
      end
    end
  end

  defp encode_tick(being, world, stimuli, winner) do
    [
      Atom.to_string(being.config.workspace),
      scale_float(being.config.broadcast_threshold),
      Integer.to_string(being.config.wm_capacity),
      Integer.to_string(world.width),
      Integer.to_string(world.height),
      format_pos(being.pos),
      to_string(World.food_at(world, being.pos) != nil),
      format_pos_list(MapSet.to_list(being.visited)),
      format_pos_list(Enum.map(being.working_memory, & &1.cell)),
      format_stimuli(stimuli),
      format_stimulus(winner)
    ]
    |> Enum.join("\t")
  end

  defp scale_float(v), do: Integer.to_string(trunc(Float.floor(v * @scale)))

  defp format_pos({x, y}), do: "#{x},#{y}"

  defp format_pos_list([]), do: "-"
  defp format_pos_list(cells), do: Enum.map_join(cells, ";", &format_pos/1)

  defp format_stimuli([]), do: "-"
  defp format_stimuli(list), do: Enum.map_join(list, ";", &format_stimulus/1)

  defp format_stimulus(nil), do: "-"

  defp format_stimulus(s) do
    dir =
      case Map.get(s, :dir) do
        d when d in [:north, :south, :east, :west] -> Atom.to_string(d)
        _ -> "-"
      end

    cell =
      case Map.get(s, :cell) do
        {x, y} -> "#{x},#{y}"
        _ -> "-"
      end

    "#{s.type}:#{scale_float(s.salience)}:#{dir}:#{cell}"
  end

  defp format_action(:eat), do: "eat"
  defp format_action(:rest), do: "rest"
  defp format_action({:move, dir}), do: Atom.to_string(dir)

  defp run_lean_oracle(lines) do
    input = Enum.join(lines, "\n") <> "\n"

    tmp =
      Path.join(System.tmp_dir!(), "organism_oracle_#{System.unique_integer([:positive])}.tsv")

    try do
      File.write!(tmp, input)
      {output, 0} = System.cmd("sh", ["-c", "\"$1\" < \"$2\"", "_", @oracle_path, tmp])
      String.split(output, "\n", trim: true)
    after
      File.rm(tmp)
    end
  end
end
