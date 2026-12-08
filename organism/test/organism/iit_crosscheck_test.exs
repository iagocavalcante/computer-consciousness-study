defmodule Organism.IitCrosscheckTest do
  @moduledoc """
  Cross-checks the Lean 4 IIT proofs (`formal/OrganismFormal/IIT.lean`) against
  Elixir's empirical `Φ*` integration proxy (`Organism.Metrics.integration/1`).

  Demonstrates live:
  1. Lean's certified exact `Φ` values:
     - `feedforwardCopy2`   → `Φ = 0` (acyclic / feedforward)
     - `recurrentCopyLoop2` → `Φ = 4` (minimal 2-node feedback loop)
     - `recurrentXorRing3`  → `Φ = 8` (3-node recurrent XOR ring)
  2. `Φ*` vs `Φ` separation: the strictly feedforward system `feedforwardCopy2`
     achieves **maximal** binary `Φ* = 1.0` bit in `Organism.Metrics.integration/1`
     even though Lean certifies `Φ = 0`.
  3. Death-collapse property (`constant_action_independent`): when actions collapse
     to a single repeated act, `Organism.Metrics.integration/1` returns `0.0`.
  """

  use ExUnit.Case, async: true

  alias Organism.Metrics

  @oracle_path Path.expand("../../../formal/.lake/build/bin/organism-oracle", __DIR__)

  test "Lean IIT oracle certifies Φ = 0 for feedforward and Φ > 0 for recurrent systems" do
    assert File.exists?(@oracle_path),
           "Lean oracle binary not found at #{@oracle_path}. Run `lake build` in `formal/`."

    {output, 0} = System.cmd(@oracle_path, ["--iit"])

    phi_by_system =
      output
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [name, val] = String.split(line, "\t")
        {name, String.to_integer(val)}
      end)

    assert phi_by_system["feedforwardCopy2"] == 0
    assert phi_by_system["recurrentCopyLoop2"] == 4
    assert phi_by_system["recurrentXorRing3"] == 8
  end

  test "separation witness: feedforwardCopy2 has IIT Φ = 0 yet maximal binary Φ* = 1.0 bit" do
    {output, 0} = System.cmd(@oracle_path, ["--iit"])

    assert output =~ "feedforwardCopy2\t0"

    # Simulate `feedforwardCopy2` where action(t+1) = node1(t+1) = node0(t) = focus(t).
    # Balanced binary inputs produce maximal mutual information I(focus; action) = 1.0 bit
    # despite zero recurrent integration (Φ = 0).
    feedforward_logs = [
      %{focus: :hunger, action: :north},
      %{focus: :food, action: :east},
      %{focus: :hunger, action: :north},
      %{focus: :food, action: :east}
    ]

    assert Metrics.integration(feedforward_logs) == 1.0
  end

  test "death-collapse theorem: constant action stream yields Φ* = 0.0 regardless of focus" do
    collapsed_logs = [
      %{focus: :hunger, action: :rest},
      %{focus: :fear, action: :rest},
      %{focus: :food, action: :rest},
      %{focus: :boredom, action: :rest},
      %{focus: :hazard, action: :rest}
    ]

    assert Metrics.integration(collapsed_logs) == 0.0
  end
end
