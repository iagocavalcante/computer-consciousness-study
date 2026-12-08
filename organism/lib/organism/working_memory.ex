defmodule Organism.WorkingMemory do
  @moduledoc """
  Working memory — a small (7±2) buffer of recently *conscious* content.

  Working memory is fed only by the global workspace: it accumulates the
  broadcast ensembles across ticks, giving the organism a short temporal context.
  Remembered hazard cells are the payload that matters — they let the Motor avoid
  danger it perceived a few ticks ago but is no longer standing next to.

  Under the ablation (`workspace: :disabled`) there is no broadcast to store, so
  working memory stays empty. That absence of temporal context is precisely the
  cost the experiment measures.
  """

  alias Organism.Being

  @doc """
  Fold this tick's broadcast into working memory.

  Only spatial, position-stable content (hazard cells) is retained, capped at the
  configured capacity, newest first. No-op when the workspace is disabled.
  """
  @spec update(Being.t(), Organism.Workspace.broadcast()) :: Being.t()
  def update(%Being{config: %{workspace: :disabled}} = being, _broadcast), do: being

  def update(%Being{config: c} = being, %{conscious: conscious}) do
    new_items =
      conscious
      |> Enum.filter(&(&1.type == :hazard and Map.has_key?(&1, :cell)))
      |> Enum.map(&%{cell: &1.cell, age: being.age})

    working_memory =
      (new_items ++ being.working_memory)
      |> Enum.uniq_by(& &1.cell)
      |> Enum.take(c.wm_capacity)

    %{being | working_memory: working_memory}
  end

  @doc "Set of hazard cells currently held in working memory."
  @spec hazard_cells(Being.t()) :: MapSet.t()
  def hazard_cells(%Being{working_memory: wm}) do
    wm |> Enum.map(& &1.cell) |> MapSet.new()
  end
end
