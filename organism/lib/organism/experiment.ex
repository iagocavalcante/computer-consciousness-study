defmodule Organism.Experiment do
  @moduledoc """
  The ignition ablation experiment.

  For each of `n` fixed seeds, generates one world and runs two organisms with
  identical bodies differing only in the Global Workspace switch — intact
  (`:enabled`) vs ablated (`:disabled`) — from the same seed. Because every run
  is deterministic, the whole experiment replays identically.

  Reports paired lifespans, the Wilcoxon signed-rank test, and the mean Φ\\*
  integration proxy per condition. `run/1` returns a summary map; `write_jsonl/2`
  persists per-seed rows for external re-analysis.
  """

  alias Organism.{Metrics, Simulation, Stats}

  @doc """
  Run the experiment. Options:

    * `:seeds`     — number of seeds (default 100) or an explicit list of seeds
    * `:profile`   — world profile (default `:hazardous`)
    * `:max_ticks` — per-life safety cap (default 5000)
  """
  @spec run(keyword()) :: map()
  def run(opts \\ []) do
    seeds =
      case Keyword.get(opts, :seeds, 100) do
        n when is_integer(n) -> Enum.to_list(1..n)
        list when is_list(list) -> list
      end

    profile = Keyword.get(opts, :profile, :hazardous)
    max_ticks = Keyword.get(opts, :max_ticks, 5000)

    rows =
      Enum.map(seeds, fn seed ->
        intact =
          Simulation.run(seed,
            profile: profile,
            config: %{workspace: :enabled},
            max_ticks: max_ticks
          )

        ablated =
          Simulation.run(seed,
            profile: profile,
            config: %{workspace: :disabled},
            max_ticks: max_ticks
          )

        %{
          seed: seed,
          intact_lifespan: intact.lifespan,
          ablated_lifespan: ablated.lifespan,
          intact_food: intact.food_eaten,
          ablated_food: ablated.food_eaten,
          intact_hazard_hits: intact.hazard_hits,
          ablated_hazard_hits: ablated.hazard_hits,
          intact_phi_star: Metrics.integration(intact.logs),
          ablated_phi_star: Metrics.integration(ablated.logs)
        }
      end)

    intact_life = Enum.map(rows, & &1.intact_lifespan)
    ablated_life = Enum.map(rows, & &1.ablated_lifespan)

    %{
      profile: profile,
      n: length(seeds),
      intact: %{
        median_lifespan: Stats.median(intact_life),
        mean_lifespan: Float.round(Stats.mean(intact_life), 2),
        mean_phi_star: Float.round(Stats.mean(Enum.map(rows, & &1.intact_phi_star)), 4),
        mean_food: Float.round(Stats.mean(Enum.map(rows, & &1.intact_food)), 2),
        mean_hazard_hits: Float.round(Stats.mean(Enum.map(rows, & &1.intact_hazard_hits)), 2)
      },
      ablated: %{
        median_lifespan: Stats.median(ablated_life),
        mean_lifespan: Float.round(Stats.mean(ablated_life), 2),
        mean_phi_star: Float.round(Stats.mean(Enum.map(rows, & &1.ablated_phi_star)), 4),
        mean_food: Float.round(Stats.mean(Enum.map(rows, & &1.ablated_food)), 2),
        mean_hazard_hits: Float.round(Stats.mean(Enum.map(rows, & &1.ablated_hazard_hits)), 2)
      },
      test: Stats.wilcoxon_signed_rank(intact_life, ablated_life),
      rows: rows
    }
  end

  @doc "Write per-seed rows to a JSONL file (one JSON object per line)."
  @spec write_jsonl(map(), Path.t()) :: :ok
  def write_jsonl(%{rows: rows}, path) do
    File.mkdir_p!(Path.dirname(path))

    body =
      rows
      |> Enum.map(&Jason.encode!/1)
      |> Enum.join("\n")

    File.write!(path, body <> "\n")
    :ok
  end

  @doc "Render a human-readable summary table as a string."
  @spec format_summary(map()) :: String.t()
  def format_summary(s) do
    t = s.test

    """
    Ignition Ablation — profile: #{s.profile}, n = #{s.n} paired seeds
    ------------------------------------------------------------------
                         intact      ablated
      median lifespan    #{pad(s.intact.median_lifespan)} #{pad(s.ablated.median_lifespan)}
      mean lifespan      #{pad(s.intact.mean_lifespan)} #{pad(s.ablated.mean_lifespan)}
      mean Φ* (bits)     #{pad(s.intact.mean_phi_star)} #{pad(s.ablated.mean_phi_star)}
      mean food eaten    #{pad(s.intact.mean_food)} #{pad(s.ablated.mean_food)}
      mean hazard hits   #{pad(s.intact.mean_hazard_hits)} #{pad(s.ablated.mean_hazard_hits)}

      Wilcoxon signed-rank: W = #{t.w}, z = #{t.z}, p = #{format_p(t.p_value)}
      effect size r = #{t.effect_size}
      intact wins/ties/losses = #{t.wins}/#{t.ties}/#{t.losses}
    """
  end

  defp pad(v), do: String.pad_leading("#{v}", 11)

  defp format_p(p) when p == 0.0, do: "< 1e-6"
  defp format_p(p), do: "#{p}"
end
