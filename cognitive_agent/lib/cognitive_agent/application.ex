defmodule CognitiveAgent.Application do
  @moduledoc """
  Application supervisor for the CognitiveAgent.

  Starts all cognitive subsystems under a supervision tree.
  """

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # PubSub for workspace broadcasting
      {Phoenix.PubSub, name: CognitiveAgent.PubSub},

      # Memory systems
      {CognitiveAgent.Memory.WorkingMemory, name: CognitiveAgent.WorkingMemory},
      {CognitiveAgent.Memory.LongTermMemory, name: CognitiveAgent.LongTermMemory},
      {CognitiveAgent.Memory.EpisodicMemory, name: CognitiveAgent.EpisodicMemory},

      # Attention mechanism
      {CognitiveAgent.Attention, name: CognitiveAgent.Attention},

      # Global workspace
      {CognitiveAgent.Workspace, name: CognitiveAgent.Workspace},

      # Metacognition
      {CognitiveAgent.Metacognition, name: CognitiveAgent.Metacognition}
    ]

    opts = [strategy: :one_for_one, name: CognitiveAgent.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
