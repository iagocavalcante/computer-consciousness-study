defmodule Organism.StatsMetricsTest do
  use ExUnit.Case, async: true
  alias Organism.{Metrics, Stats}

  describe "Stats" do
    test "median handles odd and even lengths" do
      assert Stats.median([3, 1, 2]) == 2
      assert Stats.median([1, 2, 3, 4]) == 2.5
    end

    test "wilcoxon detects a consistent shift as significant" do
      # a is uniformly larger than b -> should be highly significant
      a = Enum.map(1..30, &(&1 + 20))
      b = Enum.map(1..30, & &1)
      r = Stats.wilcoxon_signed_rank(a, b)
      assert r.wins == 30
      assert r.p_value < 0.001
      assert r.effect_size > 0.5
    end

    test "wilcoxon finds no effect for identical samples" do
      a = Enum.to_list(1..20)
      r = Stats.wilcoxon_signed_rank(a, a)
      assert r.ties == 20
      assert r.p_value == 1.0
    end

    test "normal_cdf is calibrated at known points" do
      assert_in_delta Stats.normal_cdf(0.0), 0.5, 1.0e-6
      assert_in_delta Stats.normal_cdf(1.96), 0.975, 1.0e-3
    end
  end

  describe "Metrics" do
    test "entropy of a fair coin is 1 bit" do
      assert_in_delta Metrics.entropy([:h, :t, :h, :t]), 1.0, 1.0e-9
    end

    test "entropy of a constant stream is 0" do
      assert Metrics.entropy([:x, :x, :x]) == 0.0
    end

    test "mutual information is zero for independent streams" do
      xs = [:a, :a, :b, :b]
      ys = [:p, :q, :p, :q]
      assert_in_delta Metrics.mutual_information(xs, ys), 0.0, 1.0e-9
    end

    test "mutual information equals entropy when Y is a function of X" do
      xs = [:a, :b, :a, :b]
      ys = [1, 2, 1, 2]
      assert_in_delta Metrics.mutual_information(xs, ys), 1.0, 1.0e-9
    end

    test "integration reads focus/action coupling from logs" do
      logs = [
        %{action: :north, focus: :hunger},
        %{action: :eat, focus: :food},
        %{action: :north, focus: :hunger},
        %{action: :eat, focus: :food}
      ]

      assert Metrics.integration(logs) == 1.0
    end
  end
end
