defmodule Organism.World do
  @moduledoc """
  A deterministic 2D gridworld — the organism's environment.

  The world is a plain, immutable struct. Given a seed and a difficulty profile
  its layout is reproducible, and action resolution (`apply_move/2`,
  `remove_food/2`) is exact. This purity is what lets the experiment replay any
  run byte-for-byte.

  Cells hold food (an energy value) or a hazard. The organism must forage food
  to offset metabolic drain, while hazards damage it. The `:hazardous` profile
  deliberately rings food with hazards so that survival requires *integrating*
  "I am hungry" with "there is danger there" — the scenario in which Global
  Workspace ignition is predicted to matter.
  """

  alias Organism.Rng

  @enforce_keys [:width, :height, :start, :food, :hazards]
  defstruct [:width, :height, :start, :food, :hazards, :profile]

  @type pos :: {non_neg_integer(), non_neg_integer()}
  @type t :: %__MODULE__{
          width: pos_integer(),
          height: pos_integer(),
          start: pos,
          food: %{pos => pos_integer()},
          hazards: MapSet.t(pos),
          profile: atom()
        }

  @profiles %{
    sparse: %{width: 20, height: 20, food: 8, food_value: 30, hazards: 0, ring_hazards: 0},
    mixed: %{width: 20, height: 20, food: 14, food_value: 25, hazards: 18, ring_hazards: 0},
    hazardous: %{width: 20, height: 20, food: 12, food_value: 30, hazards: 10, ring_hazards: 8}
  }

  @doc "Available difficulty profiles."
  def profiles, do: Map.keys(@profiles)

  @doc """
  Generate a world deterministically from an integer seed and a profile.

  Profiles: `:sparse`, `:mixed`, `:hazardous`.
  """
  @spec generate(integer(), atom()) :: t()
  def generate(seed, profile \\ :mixed) when is_map_key(@profiles, profile) do
    params = @profiles[profile]
    rng = Rng.new(seed)
    start = {div(params.width, 2), div(params.height, 2)}

    all_cells =
      for x <- 0..(params.width - 1), y <- 0..(params.height - 1), {x, y} != start, do: {x, y}

    {food_cells, rng} = sample(all_cells, params.food, rng)
    food = Map.new(food_cells, &{&1, params.food_value})

    remaining = Enum.reject(all_cells, &Map.has_key?(food, &1))
    {scatter_hazards, rng} = sample(remaining, params.hazards, rng)

    # Ring hazards: place hazards adjacent to food to force integration/detours.
    {ring_hazards, _rng} = ring_food(food_cells, params.ring_hazards, food, start, rng)

    hazards = MapSet.new(scatter_hazards ++ ring_hazards)

    %__MODULE__{
      width: params.width,
      height: params.height,
      start: start,
      food: food,
      hazards: hazards,
      profile: profile
    }
  end

  @doc "Energy value of food at `pos`, or nil if none."
  @spec food_at(t(), pos) :: pos_integer() | nil
  def food_at(%__MODULE__{food: food}, pos), do: Map.get(food, pos)

  @doc "Whether a hazard occupies `pos`."
  @spec hazard_at?(t(), pos) :: boolean()
  def hazard_at?(%__MODULE__{hazards: hazards}, pos), do: MapSet.member?(hazards, pos)

  @doc "Remove (consume) the food at `pos`."
  @spec remove_food(t(), pos) :: t()
  def remove_food(%__MODULE__{food: food} = w, pos), do: %{w | food: Map.delete(food, pos)}

  @doc "Clamp a position to the grid bounds."
  @spec clamp(t(), {integer(), integer()}) :: pos
  def clamp(%__MODULE__{width: w, height: h}, {x, y}) do
    {x |> max(0) |> min(w - 1), y |> max(0) |> min(h - 1)}
  end

  @doc "The four orthogonal neighbors of a cell (unclamped)."
  @spec neighbors(pos) :: [pos]
  def neighbors({x, y}), do: [{x, y - 1}, {x, y + 1}, {x + 1, y}, {x - 1, y}]

  @doc "Apply a direction to a position, clamped to the grid."
  @spec step(t(), pos, :north | :south | :east | :west | :stay) :: pos
  def step(w, {x, y}, dir) do
    delta =
      case dir do
        :north -> {0, -1}
        :south -> {0, 1}
        :east -> {1, 0}
        :west -> {-1, 0}
        :stay -> {0, 0}
      end

    {dx, dy} = delta
    clamp(w, {x + dx, y + dy})
  end

  @doc """
  Nearest food relative to `pos`: `{direction, manhattan_distance}`.

  Returns `{:here, 0}` if standing on food and `{nil, nil}` if no food remains.
  Direction is the dominant axis toward the closest food cell.
  """
  @spec nearest_food(t(), pos) :: {atom() | nil, non_neg_integer() | nil}
  def nearest_food(%__MODULE__{food: food}, _pos) when map_size(food) == 0, do: {nil, nil}

  def nearest_food(%__MODULE__{food: food}, {px, py} = pos) do
    {fx, fy} =
      food
      |> Map.keys()
      |> Enum.min_by(fn {x, y} -> abs(x - px) + abs(y - py) end)

    dist = abs(fx - px) + abs(fy - py)

    dir =
      cond do
        {fx, fy} == pos -> :here
        abs(fx - px) >= abs(fy - py) and fx > px -> :east
        abs(fx - px) >= abs(fy - py) and fx < px -> :west
        fy > py -> :south
        true -> :north
      end

    {dir, dist}
  end

  @doc "Whether any orthogonal neighbor of `pos` is a hazard."
  @spec hazard_adjacent?(t(), pos) :: boolean()
  def hazard_adjacent?(w, pos), do: Enum.any?(neighbors(pos), &hazard_at?(w, &1))

  # --- generation helpers ---

  defp sample(_cells, 0, rng), do: {[], rng}

  defp sample(cells, n, rng) do
    take = min(n, length(cells))

    {picked, _pool, rng} =
      Enum.reduce(1..take, {[], cells, rng}, fn _, {acc, pool, rng} ->
        {idx, rng} = Rng.int(rng, length(pool))
        cell = Enum.at(pool, idx)
        {[cell | acc], List.delete_at(pool, idx), rng}
      end)

    {picked, rng}
  end

  defp ring_food(_food_cells, 0, _food, _start, rng), do: {[], rng}

  defp ring_food(food_cells, n, food, start, rng) do
    candidates =
      food_cells
      |> Enum.flat_map(&neighbors/1)
      |> Enum.uniq()
      |> Enum.reject(fn c -> c == start or Map.has_key?(food, c) end)

    sample(candidates, n, rng)
  end
end
