# Watch a single organism live and die in the terminal.
#
#   mix run experiments/watch.exs [--seed N] [--profile P] [--ablated] [--fps F]
#
# Renches the gridworld each tick: @ organism, * food, x hazard, . visited.
# Use --ablated to watch the workspace-disabled organism for comparison.

{opts, _, _} =
  OptionParser.parse(System.argv(),
    strict: [seed: :integer, profile: :string, ablated: :boolean, fps: :integer, max: :integer]
  )

seed = Keyword.get(opts, :seed, 42)
profile = Keyword.get(opts, :profile, "hazardous") |> String.to_atom()
ablated = Keyword.get(opts, :ablated, false)
fps = Keyword.get(opts, :fps, 12)
max_ticks = Keyword.get(opts, :max, 5000)
config = if ablated, do: %{workspace: :disabled}, else: %{workspace: :enabled}

world = Organism.World.generate(seed, profile)
being = Organism.Being.new(world, seed, config)
sleep_ms = max(div(1000, fps), 1)

render = fn being, world, log ->
  IO.write(IO.ANSI.clear() <> IO.ANSI.home())

  rows =
    for y <- 0..(world.height - 1) do
      for x <- 0..(world.width - 1) do
        cell = {x, y}

        cond do
          being.pos == cell -> "@"
          Organism.World.hazard_at?(world, cell) -> "x"
          Organism.World.food_at(world, cell) != nil -> "*"
          MapSet.member?(being.visited, cell) -> "·"
          true -> " "
        end
      end
      |> Enum.join("")
    end
    |> Enum.join("\n")

  bar = fn v -> String.duplicate("#", round(v / 5)) end

  IO.puts(rows)
  IO.puts("")

  IO.puts(
    "condition: #{if ablated, do: "ABLATED (no workspace)", else: "INTACT (workspace)"}   seed: #{seed}   profile: #{profile}"
  )

  IO.puts(
    "age #{log.age}  focus #{inspect(log.focus)}  action #{log.action}  ignited #{log.ignited}"
  )

  IO.puts(
    "energy  [#{String.pad_trailing(bar.(being.energy), 20)}] #{Float.round(being.energy, 1)}"
  )

  IO.puts(
    "arousal #{Float.round(being.arousal, 2)}   boredom #{Float.round(being.novelty_hunger, 2)}"
  )
end

loop = fn loop, being, world, ticks ->
  {being2, world2, log} = Organism.Mind.step(being, world)
  render.(being2, world2, log)
  Process.sleep(sleep_ms)

  cond do
    not being2.alive ->
      IO.puts("\n*** the organism has died at age #{being2.age} ***")

    ticks <= 0 ->
      IO.puts("\n(reached max ticks; still alive at age #{being2.age})")

    true ->
      loop.(loop, being2, world2, ticks - 1)
  end
end

loop.(loop, being, world, max_ticks)
