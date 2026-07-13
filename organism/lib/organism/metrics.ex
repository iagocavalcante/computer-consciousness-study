defmodule Organism.Metrics do
  @moduledoc """
  Information-theoretic metrics over an organism's run.

  The centerpiece is `integration/1`, a deliberately-labelled **Φ\\* proxy** — it
  is *not* IIT's Φ (which requires searching over all partitions of the system).
  Instead it measures the mutual information between the attention stream (what is
  focal) and the motor stream (what is done), in bits. When the Global Workspace
  couples perception to action, the motor's choices carry more information about
  the focus, so this coupling rises; near death, as behavior collapses into a
  single repeated act, it falls toward zero.

  We report it as a transparent, reproducible coupling measure and are explicit
  about what it is and is not. See `docs/plans` and the paper's methods section.
  """

  @doc "Shannon entropy (bits) of a list of discrete symbols."
  @spec entropy([term()]) :: float()
  def entropy([]), do: 0.0

  def entropy(symbols) do
    n = length(symbols)

    symbols
    |> Enum.frequencies()
    |> Map.values()
    |> Enum.reduce(0.0, fn count, acc ->
      p = count / n
      acc - p * :math.log2(p)
    end)
  end

  @doc """
  Mutual information (bits) between two aligned symbol streams:
  `I(X;Y) = H(X) + H(Y) - H(X,Y)`.
  """
  @spec mutual_information([term()], [term()]) :: float()
  def mutual_information(xs, ys) when length(xs) == length(ys) do
    joint = Enum.zip(xs, ys)
    hx = entropy(xs)
    hy = entropy(ys)
    hxy = entropy(joint)
    max(0.0, hx + hy - hxy)
  end

  @doc """
  Φ\\* integration proxy for a run: mutual information between the per-tick focus
  and action streams taken from `logs`.
  """
  @spec integration([map()]) :: float()
  def integration(logs) do
    live = Enum.reject(logs, &(&1.action == :none))
    focus = Enum.map(live, & &1.focus)
    action = Enum.map(live, & &1.action)
    Float.round(mutual_information(focus, action), 4)
  end

  @doc """
  Windowed Φ\\* trajectory: integration computed over a sliding window of `size`
  ticks, stepped by `step`. Returns `[{end_tick, phi_star}]`, useful for showing
  the collapse of integration as the organism approaches death.
  """
  @spec integration_trajectory([map()], pos_integer(), pos_integer()) :: [{integer(), float()}]
  def integration_trajectory(logs, size \\ 30, step \\ 10) do
    live = Enum.reject(logs, &(&1.action == :none))

    if length(live) < size do
      []
    else
      0..(length(live) - size)//step
      |> Enum.map(fn start ->
        window = Enum.slice(live, start, size)
        {start + size, integration(window)}
      end)
    end
  end
end
