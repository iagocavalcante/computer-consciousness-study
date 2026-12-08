defmodule Organism.Attention do
  @moduledoc """
  Attention — salience-based competition for a single primary focus.

  All stimuli (internal and external) compete; the most salient wins. Ties are
  broken by the organism's threaded PRNG so the choice is deterministic yet not
  positionally biased. Attention selects *what* is focal; the Workspace decides
  what becomes globally available.
  """

  alias Organism.Rng

  @doc """
  Select the single winning stimulus from a list. Returns `{winner, rng}`.

  Returns `{nil, rng}` if there are no stimuli.
  """
  @spec compete([map()], Rng.t()) :: {map() | nil, Rng.t()}
  def compete([], rng), do: {nil, rng}

  def compete(stimuli, rng) do
    max_salience = stimuli |> Enum.map(& &1.salience) |> Enum.max()
    leaders = Enum.filter(stimuli, &(&1.salience == max_salience))

    case leaders do
      [only] -> {only, rng}
      many -> Rng.choose(rng, many)
    end
  end
end
