# Ignition Ablation experiment runner.
#
#   mix run experiments/ignition_ablation.exs [--seeds N] [--profile P] [--out FILE]
#
# Profiles: sparse | mixed | hazardous. Defaults: 100 seeds, hazardous.
# Writes per-seed rows to results/<profile>_<n>seeds.jsonl and prints a summary.

{opts, _, _} =
  OptionParser.parse(System.argv(),
    strict: [seeds: :integer, profile: :string, out: :string, max_ticks: :integer]
  )

seeds = Keyword.get(opts, :seeds, 100)
profile = Keyword.get(opts, :profile, "hazardous") |> String.to_atom()
max_ticks = Keyword.get(opts, :max_ticks, 5000)

unless profile in Organism.World.profiles() do
  IO.puts(
    :stderr,
    "Unknown profile #{profile}. Choose one of: #{inspect(Organism.World.profiles())}"
  )

  System.halt(1)
end

out = Keyword.get(opts, :out, "results/#{profile}_#{seeds}seeds.jsonl")

IO.puts("Running ignition ablation: #{seeds} seeds, profile #{profile} ...")
summary = Organism.Experiment.run(seeds: seeds, profile: profile, max_ticks: max_ticks)

Organism.Experiment.write_jsonl(summary, out)

IO.puts("")
IO.puts(Organism.Experiment.format_summary(summary))
IO.puts("Per-seed rows written to #{out}")
