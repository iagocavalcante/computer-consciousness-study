defmodule Organism.Stats do
  @moduledoc """
  Minimal statistics for the paired ablation experiment.

  Implements the Wilcoxon signed-rank test (normal approximation with continuity
  correction and tie-corrected ranks), plus supporting descriptives. The normal
  approximation is appropriate for the experiment's default n = 100 paired seeds.
  Everything is pure and unit-tested against hand-computable cases.
  """

  @doc "Median of a numeric list (mean of the two middle values for even n)."
  @spec median([number()]) :: number()
  def median([]), do: nil

  def median(xs) do
    sorted = Enum.sort(xs)
    n = length(sorted)
    mid = div(n, 2)

    if rem(n, 2) == 1 do
      Enum.at(sorted, mid)
    else
      (Enum.at(sorted, mid - 1) + Enum.at(sorted, mid)) / 2
    end
  end

  @doc "Arithmetic mean."
  @spec mean([number()]) :: float()
  def mean([]), do: 0.0
  def mean(xs), do: Enum.sum(xs) / length(xs)

  @doc """
  Wilcoxon signed-rank test for paired samples `a` (e.g. intact) vs `b`
  (ablated). Returns a map with the statistic, z, two-sided p-value, effect size
  `r = z / sqrt(n)`, and descriptive win/tie/loss counts.

  Zero differences are dropped (standard Wilcoxon handling).
  """
  @spec wilcoxon_signed_rank([number()], [number()]) :: map()
  def wilcoxon_signed_rank(a, b) when length(a) == length(b) do
    diffs = Enum.zip(a, b) |> Enum.map(fn {x, y} -> x - y end)
    nonzero = Enum.reject(diffs, &(&1 == 0))
    n = length(nonzero)

    wins = Enum.count(diffs, &(&1 > 0))
    losses = Enum.count(diffs, &(&1 < 0))
    ties = Enum.count(diffs, &(&1 == 0))

    if n < 1 do
      %{
        n: 0,
        w: 0.0,
        z: 0.0,
        p_value: 1.0,
        effect_size: 0.0,
        wins: wins,
        losses: losses,
        ties: ties
      }
    else
      ranks = signed_ranks(nonzero)

      w_plus =
        ranks |> Enum.filter(fn {d, _r} -> d > 0 end) |> Enum.map(&elem(&1, 1)) |> Enum.sum()

      w_minus =
        ranks |> Enum.filter(fn {d, _r} -> d < 0 end) |> Enum.map(&elem(&1, 1)) |> Enum.sum()

      w = min(w_plus, w_minus)

      mean_w = n * (n + 1) / 4
      sd_w = :math.sqrt(n * (n + 1) * (2 * n + 1) / 24)
      # continuity correction toward the mean
      z = if sd_w == 0.0, do: 0.0, else: (w - mean_w + 0.5) / sd_w
      p = 2.0 * (1.0 - normal_cdf(abs(z)))

      %{
        n: n,
        w: w,
        w_plus: w_plus,
        w_minus: w_minus,
        z: Float.round(z, 4),
        p_value: Float.round(min(p, 1.0), 6),
        effect_size: Float.round(abs(z) / :math.sqrt(n), 4),
        wins: wins,
        losses: losses,
        ties: ties
      }
    end
  end

  # Rank absolute differences, assigning average ranks to ties, and pair each
  # rank back with the sign of its difference.
  defp signed_ranks(diffs) do
    indexed =
      diffs
      |> Enum.map(&{&1, abs(&1)})
      |> Enum.sort_by(&elem(&1, 1))

    magnitudes = Enum.map(indexed, &elem(&1, 1))
    avg_ranks = average_ranks(magnitudes)

    Enum.zip(indexed, avg_ranks) |> Enum.map(fn {{d, _abs}, r} -> {d, r} end)
  end

  # Assign 1-based ranks, averaging positions within groups of equal magnitude.
  defp average_ranks(sorted_magnitudes) do
    sorted_magnitudes
    |> Enum.with_index(1)
    |> Enum.chunk_by(fn {mag, _pos} -> mag end)
    |> Enum.flat_map(fn group ->
      positions = Enum.map(group, &elem(&1, 1))
      avg = Enum.sum(positions) / length(positions)
      Enum.map(group, fn _ -> avg end)
    end)
  end

  @doc "Standard normal CDF via the erf approximation (Abramowitz & Stegun 7.1.26)."
  @spec normal_cdf(number()) :: float()
  def normal_cdf(x) do
    0.5 * (1.0 + erf(x / :math.sqrt(2.0)))
  end

  defp erf(x) do
    sign = if x < 0, do: -1.0, else: 1.0
    x = abs(x)

    t = 1.0 / (1.0 + 0.3275911 * x)

    y =
      1.0 -
        ((((1.061405429 * t - 1.453152027) * t + 1.421413741) * t - 0.284496736) * t + 0.254829592) *
          t * :math.exp(-x * x)

    sign * y
  end
end
