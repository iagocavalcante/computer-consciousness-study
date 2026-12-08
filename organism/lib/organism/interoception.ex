defmodule Organism.Interoception do
  @moduledoc """
  Interoception — sensing the body's own state.

  Turns the homeostatic drives into internal stimuli that compete for the
  global workspace *on equal footing with external perceptions*. This is the
  design's core commitment: hunger and fear are not privileged control signals,
  they are contents that must win attention like anything else. A drive only
  speaks up in proportion to how far out of range it is.
  """

  alias Organism.Being

  @doc """
  Produce interoceptive stimuli from the current drives.

  Returns a list of `%{type, salience, dir}` maps (dir is nil — drives have no
  spatial direction of their own).
  """
  @spec sense(Being.t()) :: [map()]
  def sense(%Being{} = b) do
    [
      %{type: :hunger, salience: hunger_salience(b), dir: nil},
      %{type: :fear, salience: b.arousal, dir: nil},
      %{type: :boredom, salience: b.novelty_hunger * 0.6, dir: nil}
    ]
    |> Enum.filter(&(&1.salience > 0.0))
  end

  # Emptier tanks shout louder. Full energy is silent; empty is maximal.
  defp hunger_salience(%Being{energy: e, config: c}) do
    (c.max_energy - e) / c.max_energy
  end
end
