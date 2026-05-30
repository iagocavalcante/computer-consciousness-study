# CogAgent Evaluation Runner
#
# Runs comprehensive benchmarks and generates reports.
#
# Usage:
#   mix run examples/evaluation.exs
#   mix run examples/evaluation.exs --format=json > results.json
#   mix run examples/evaluation.exs --format=markdown > results.md
#   mix run examples/evaluation.exs --iterations=100

alias CognitiveAgent.Evaluation.{Benchmarks, Report}

IO.puts("""
╔═══════════════════════════════════════════════════════════════╗
║              CogAgent Evaluation Suite                         ║
║                                                               ║
║  Based on cognitive science paradigms:                        ║
║  - Attentional Blink (Raymond et al., 1992)                   ║
║  - Change Detection (Rensink et al., 1997)                    ║
║  - Serial Position Effect (Murdock, 1962)                     ║
║  - Stroop Interference (Stroop, 1935)                         ║
║  - Workspace Ignition (Dehaene et al., 2011)                  ║
║  - Metacognitive Monitoring (Flavell, 1979)                   ║
║  - Memory Consolidation (Ebbinghaus, 1885)                    ║
╚═══════════════════════════════════════════════════════════════╝
""")

# Parse command line arguments
args = System.argv()
format = Enum.find_value(args, "console", fn arg ->
  case String.split(arg, "=") do
    ["--format", fmt] -> fmt
    _ -> nil
  end
end)

iterations = Enum.find_value(args, 30, fn arg ->
  case String.split(arg, "=") do
    ["--iterations", n] -> String.to_integer(n)
    _ -> nil
  end
end)

IO.puts("Configuration:")
IO.puts("  Format: #{format}")
IO.puts("  Iterations per benchmark: #{iterations}")
IO.puts("")

# Start the cognitive agent
IO.puts("Starting cognitive agent...")
{:ok, _} = Application.ensure_all_started(:cognitive_agent)
Process.sleep(500)  # Wait for processes to initialize

agent = %{
  working_memory: CognitiveAgent.WorkingMemory,
  long_term_memory: CognitiveAgent.LongTermMemory,
  episodic_memory: CognitiveAgent.EpisodicMemory,
  attention: CognitiveAgent.Attention,
  workspace: CognitiveAgent.Workspace,
  metacognition: CognitiveAgent.Metacognition
}

IO.puts("Agent started successfully.\n")

# Run benchmarks
IO.puts("Running benchmarks (this may take a few minutes)...")
IO.puts("")

start_time = System.monotonic_time(:millisecond)

results = Benchmarks.run_all(agent, iterations: iterations)

end_time = System.monotonic_time(:millisecond)
total_time = (end_time - start_time) / 1000

IO.puts("\nBenchmarks completed in #{Float.round(total_time, 2)} seconds.\n")

# Generate report
case format do
  "json" ->
    json = Report.json_report(results)
    IO.puts(json)

  "markdown" ->
    md = Report.markdown_report(results)
    IO.puts(md)

  "latex" ->
    latex = Report.latex_table(results)
    IO.puts(latex)

  _ ->
    Report.console_report(results)
end

IO.puts("\n✨ Evaluation complete!")
