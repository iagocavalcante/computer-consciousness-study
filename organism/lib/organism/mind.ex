defmodule Organism.Mind do
  @moduledoc """
  One deterministic tick of life.

  `step/2` composes the whole cognitive-metabolic cycle as a pure function of
  `{Being, World}`:

      drain → perceive (interoception + sensorium) → attend → ignite (workspace)
            → remember → act (motor) → resolve effects

  Because it is pure and threads its own PRNG, replaying the same seed reproduces
  every tick exactly — the property the ablation experiment relies on. The
  `Organism.Life` process adds only the heartbeat and mortality around this.
  """

  alias Organism.{
    Attention,
    Being,
    Interoception,
    Metabolism,
    Motor,
    Sensorium,
    WorkingMemory,
    Workspace,
    World
  }

  @doc """
  Advance the organism and world by one tick.

  Returns `{being, world, log}` where `log` is a flat map of telemetry for this
  tick (used by the metrics/visualizer). A starved organism (energy exhausted by
  the drain) takes no action and is returned with `alive: false`.
  """
  @spec step(Being.t(), World.t()) :: {Being.t(), World.t(), map()}
  def step(%Being{} = being, %World{} = world) do
    being = Metabolism.drain(being)

    if Metabolism.dead?(being) do
      being = %{being | alive: false}
      {being, world, log(being, nil, %{focus: nil, conscious: [], ignited: false}, :none)}
    else
      stimuli = Interoception.sense(being) ++ Sensorium.sense(being, world)
      {winner, rng} = Attention.compete(stimuli, being.rng)
      being = %{being | rng: rng}

      broadcast = Workspace.broadcast(stimuli, winner, being)
      being = WorkingMemory.update(being, broadcast)

      {action, being} = Motor.decide(broadcast, being, world)
      {world, effects} = apply_action(action, being, world)
      being = Metabolism.resolve(being, effects)
      being = %{being | alive: not Metabolism.dead?(being)}

      {being, world, log(being, winner, broadcast, action)}
    end
  end

  # Resolve an action against the world, returning the new world and the effects
  # map the metabolism folds back in.
  defp apply_action(:eat, being, world) do
    value = World.food_at(world, being.pos)
    world = if value, do: World.remove_food(world, being.pos), else: world
    {world, %{new_pos: being.pos, ate: value, hazard: false, fresh: false}}
  end

  defp apply_action(:rest, being, world) do
    {world, %{new_pos: being.pos, ate: nil, hazard: false, fresh: false}}
  end

  defp apply_action({:move, dir}, being, world) do
    new_pos = World.step(world, being.pos, dir)

    effects = %{
      new_pos: new_pos,
      ate: nil,
      hazard: World.hazard_at?(world, new_pos),
      fresh: not MapSet.member?(being.visited, new_pos)
    }

    {world, effects}
  end

  defp log(being, winner, broadcast, action) do
    %{
      age: being.age,
      pos: being.pos,
      energy: Float.round(being.energy, 2),
      arousal: Float.round(being.arousal, 3),
      novelty_hunger: Float.round(being.novelty_hunger, 3),
      focus: winner && winner.type,
      ignited: broadcast.ignited,
      conscious_size: length(broadcast.conscious),
      action: action_label(action),
      alive: being.alive
    }
  end

  defp action_label(:eat), do: :eat
  defp action_label(:rest), do: :rest
  defp action_label(:none), do: :none
  defp action_label({:move, dir}), do: dir
end
