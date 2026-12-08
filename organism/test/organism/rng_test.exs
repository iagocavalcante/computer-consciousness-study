defmodule Organism.RngTest do
  use ExUnit.Case, async: true
  alias Organism.Rng

  test "same seed produces the same sequence" do
    a = Rng.new(42)
    b = Rng.new(42)

    {va, _} = Rng.uniform(a)
    {vb, _} = Rng.uniform(b)
    assert va == vb
  end

  test "different seeds produce different sequences" do
    {va, _} = Rng.uniform(Rng.new(1))
    {vb, _} = Rng.uniform(Rng.new(2))
    refute va == vb
  end

  test "threading advances the state deterministically" do
    r0 = Rng.new(7)
    {x1, r1} = Rng.uniform(r0)
    {x2, _r2} = Rng.uniform(r1)
    # a second identical thread reproduces both draws
    r0b = Rng.new(7)
    {y1, r1b} = Rng.uniform(r0b)
    {y2, _} = Rng.uniform(r1b)
    assert {x1, x2} == {y1, y2}
  end

  test "int/2 stays in range and is reproducible" do
    r = Rng.new(99)
    {n, _} = Rng.int(r, 6)
    assert n in 0..5
    {n2, _} = Rng.int(Rng.new(99), 6)
    assert n == n2
  end

  test "choose picks a deterministic element" do
    r = Rng.new(3)
    {a, _} = Rng.choose(r, [:n, :s, :e, :w])
    {b, _} = Rng.choose(Rng.new(3), [:n, :s, :e, :w])
    assert a == b
    assert a in [:n, :s, :e, :w]
  end
end
