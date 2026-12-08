defmodule Organism.Rng do
  @moduledoc """
  A pure, explicitly-threaded pseudo-random number generator.

  Wraps Erlang's `:rand` in its *stateful-but-explicit* form (`_s` functions),
  which take and return a generator state instead of using the process
  dictionary. Threading the state by hand is what makes every organism step
  reproducible: the same seed always yields the same sequence, regardless of
  which process (or how many processes) consume it.

  This is the backbone of the reproducibility guarantee for the ignition
  ablation experiment.
  """

  @algo :exsss

  @opaque t :: {atom(), term()}

  @doc "Create a generator from an integer seed."
  @spec new(integer()) :: t()
  def new(seed) when is_integer(seed) do
    :rand.seed_s(@algo, {seed, seed * 2 + 1, seed * 3 + 7})
  end

  @doc "Draw a float in [0.0, 1.0). Returns `{value, next_rng}`."
  @spec uniform(t()) :: {float(), t()}
  def uniform(rng) do
    :rand.uniform_s(rng)
  end

  @doc """
  Draw an integer in `0..n-1`. Returns `{value, next_rng}`.

  `:rand.uniform_s/2` returns `1..n`; we shift to a 0-based range.
  """
  @spec int(t(), pos_integer()) :: {non_neg_integer(), t()}
  def int(rng, n) when is_integer(n) and n > 0 do
    {v, rng2} = :rand.uniform_s(n, rng)
    {v - 1, rng2}
  end

  @doc "Pick a deterministic element from a non-empty list. Returns `{element, next_rng}`."
  @spec choose(t(), nonempty_list(a)) :: {a, t()} when a: term()
  def choose(rng, list) when is_list(list) and list != [] do
    {i, rng2} = int(rng, length(list))
    {Enum.at(list, i), rng2}
  end
end
