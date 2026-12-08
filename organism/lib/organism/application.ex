defmodule Organism.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Organisms live under this supervisor. Nothing is spawned at boot; use
      # `Organism.spawn_life/1` to bring one to life and observe it.
      {DynamicSupervisor, name: Organism.Habitat, strategy: :one_for_one}
    ]

    opts = [strategy: :one_for_one, name: Organism.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
