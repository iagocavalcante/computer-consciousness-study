defmodule Organism.Workspace do
  @moduledoc """
  The Global Workspace — the organism's "consciousness", and the variable under
  test in the ignition ablation experiment.

  Per Global Workspace Theory (Baars), specialist processes compete and the
  winners are *broadcast* to a global workspace, making them simultaneously
  available to every other process. That simultaneous availability is what lets
  the Motor integrate "I am hungry" with "there is a hazard to the east" in the
  same instant.

  The ablation switch lives here:

    * `:enabled`  — every stimulus above threshold enters the workspace and is
      broadcast as a coherent conscious ensemble. Ignition occurs.
    * `:disabled` — no workspace. Only the single attentional winner is available
      downstream; specialists cannot share. No ignition.

  This is the *only* mechanistic difference between the two experimental
  conditions.
  """

  alias Organism.Being

  @type broadcast :: %{
          focus: map() | nil,
          conscious: [map()],
          ignited: boolean()
        }

  @doc """
  Form the conscious broadcast from the competing stimuli and the attentional
  winner, according to the organism's workspace configuration.
  """
  @spec broadcast([map()], map() | nil, Being.t()) :: broadcast()
  def broadcast(stimuli, winner, %Being{config: %{workspace: :enabled} = c}) do
    conscious = Enum.filter(stimuli, &(&1.salience >= c.broadcast_threshold))
    conscious = ensure_member(conscious, winner)
    %{focus: winner, conscious: conscious, ignited: conscious != []}
  end

  def broadcast(_stimuli, winner, %Being{config: %{workspace: :disabled}}) do
    # No global workspace: only the single attended item is available downstream.
    %{focus: winner, conscious: List.wrap(winner), ignited: false}
  end

  defp ensure_member(list, nil), do: list

  defp ensure_member(list, winner) do
    if winner in list, do: list, else: [winner | list]
  end
end
