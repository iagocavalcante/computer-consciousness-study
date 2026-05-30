defmodule CognitiveAgent.Evaluation.Metrics do
  @moduledoc """
  Cognitive Metrics - Measurement instruments for evaluating the agent.

  Based on established cognitive science paradigms:
  - Capacity limits (Miller, 1956)
  - Attention capture (Posner, 1980)
  - Memory consolidation (Ebbinghaus, 1885)
  - Workspace access (Baars, 1988)
  - Metacognitive accuracy (Flavell, 1979)

  Each metric produces quantitative scores that can be compared
  against theoretical predictions and baselines.
  """

  @doc """
  Calculate working memory utilization over time.

  Theory: Working memory has capacity of 7±2 items (Miller, 1956).
  We measure:
  - Peak utilization (should not exceed capacity)
  - Average utilization (typical operating range)
  - Eviction rate (how often items are displaced)

  Returns: %{peak: float, avg: float, evictions: int, violations: int}
  """
  def working_memory_efficiency(wm_history) when is_list(wm_history) do
    sizes = Enum.map(wm_history, & &1.size)
    capacities = Enum.map(wm_history, & &1.capacity)

    peak = Enum.max(sizes)
    avg = Enum.sum(sizes) / length(sizes)
    max_capacity = Enum.max(capacities)

    violations = Enum.count(sizes, &(&1 > max_capacity))

    %{
      peak_utilization: peak / max_capacity,
      avg_utilization: avg / max_capacity,
      peak_absolute: peak,
      capacity: max_capacity,
      violations: violations,
      utilization_ratio: avg / max_capacity
    }
  end

  @doc """
  Measure attention capture effectiveness.

  Theory: Salient stimuli should capture attention (Posner, 1980).
  We measure:
  - Capture rate for high-salience stimuli (>0.7)
  - Rejection rate for low-salience stimuli (<0.3)
  - Response time to capture

  Returns: %{capture_rate: float, rejection_rate: float, avg_response_time: float}
  """
  def attention_capture_effectiveness(attention_events) when is_list(attention_events) do
    high_salience = Enum.filter(attention_events, &(&1.salience > 0.7))
    low_salience = Enum.filter(attention_events, &(&1.salience < 0.3))

    high_captured = Enum.count(high_salience, &(&1.result == :captured))
    low_captured = Enum.count(low_salience, &(&1.result == :captured))

    capture_rate = if length(high_salience) > 0, do: high_captured / length(high_salience), else: 0
    rejection_rate = if length(low_salience) > 0, do: 1 - (low_captured / length(low_salience)), else: 0

    response_times = Enum.map(attention_events, & &1.response_time)
    avg_response = Enum.sum(response_times) / length(response_times)

    %{
      capture_rate: capture_rate,
      rejection_rate: rejection_rate,
      selective_index: (capture_rate + rejection_rate) / 2,
      avg_response_time: avg_response,
      total_events: length(attention_events)
    }
  end

  @doc """
  Measure memory consolidation effectiveness.

  Theory: Memories should consolidate from working to long-term (Ebbinghaus, 1885).
  We measure:
  - Consolidation rate (items moved to LTM)
  - Retrieval accuracy (correct items recalled)
  - Interference effects (similar items confused)

  Returns: %{consolidation_rate: float, retrieval_accuracy: float, interference: float}
  """
  def memory_consolidation_effectiveness(consolidation_events) when is_list(consolidation_events) do
    total_items = length(consolidation_events)
    consolidated = Enum.count(consolidation_events, &(&1.consolidated == true))

    retrieval_tests = Enum.filter(consolidation_events, &(&1.retrieval_test != nil))
    correct_retrievals = Enum.count(retrieval_tests, &(&1.retrieval_correct == true))

    interference_tests = Enum.filter(consolidation_events, &(&1.interference_test != nil))
    interference_errors = Enum.count(interference_tests, &(&1.interference_error == true))

    %{
      consolidation_rate: if(total_items > 0, do: consolidated / total_items, else: 0),
      retrieval_accuracy: if(length(retrieval_tests) > 0, do: correct_retrievals / length(retrieval_tests), else: 0),
      interference_rate: if(length(interference_tests) > 0, do: interference_errors / length(interference_tests), else: 0),
      total_items: total_items
    }
  end

  @doc """
  Measure workspace access patterns.

  Theory: Conscious information should be globally broadcast (Baars, 1988).
  We measure:
  - Broadcast success rate
  - Subscriber reach (how many modules receive broadcast)
  - Integration rate (how often items are integrated)

  Returns: %{broadcast_rate: float, avg_subscribers: float, integration_rate: float}
  """
  def workspace_access_effectiveness(workspace_events) when is_list(workspace_events) do
    total_submissions = length(workspace_events)
    successful = Enum.count(workspace_events, &(&1.result == :entered))

    subscriber_counts = Enum.map(workspace_events, & &1.subscriber_count)
    avg_subscribers = Enum.sum(subscriber_counts) / length(subscriber_counts)

    integrated = Enum.count(workspace_events, &(&1.integrated == true))

    %{
      broadcast_rate: if(total_submissions > 0, do: successful / total_submissions, else: 0),
      avg_subscribers: avg_subscribers,
      integration_rate: if(successful > 0, do: integrated / successful, else: 0),
      total_submissions: total_submissions
    }
  end

  @doc """
  Measure metacognitive accuracy.

  Theory: Metacognition should accurately predict performance (Flavell, 1979).
  We measure:
  - Calibration (confidence vs actual accuracy)
  - Overconfidence/underconfidence bias
  - Strategy selection appropriateness

  Returns: %{calibration: float, bias: float, strategy_accuracy: float}
  """
  def metacognitive_accuracy(metacognitive_events) when is_list(metacognitive_events) do
    confidence_estimates = Enum.map(metacognitive_events, & &1.confidence)
    actual_outcomes = Enum.map(metacognitive_events, & &1.actual_outcome)

    # Calibration: correlation between confidence and outcome
    calibration = correlation(confidence_estimates, actual_outcomes)

    # Bias: average difference between confidence and outcome
    biases = Enum.zip(confidence_estimates, actual_outcomes)
    |> Enum.map(fn {conf, out} -> conf - out end)
    avg_bias = Enum.sum(biases) / length(biases)

    # Strategy appropriateness
    strategy_tests = Enum.filter(metacognitive_events, &(&1.strategy_appropriate != nil))
    appropriate = Enum.count(strategy_tests, &(&1.strategy_appropriate == true))

    %{
      calibration: calibration,
      bias: avg_bias,
      overconfidence: if(avg_bias > 0.1, do: true, else: false),
      underconfidence: if(avg_bias < -0.1, do: true, else: false),
      strategy_accuracy: if(length(strategy_tests) > 0, do: appropriate / length(strategy_tests), else: 0),
      total_events: length(metacognitive_events)
    }
  end

  @doc """
  Measure processing latency across subsystems.

  Returns: %{perception: float, thinking: float, recall: float, total: float}
  """
  def processing_latency(timing_events) when is_list(timing_events) do
    by_type = Enum.group_by(timing_events, & &1.type)

    %{
      perception: average_time(Map.get(by_type, :perception, [])),
      thinking: average_time(Map.get(by_type, :thinking, [])),
      recall: average_time(Map.get(by_type, :recall, [])),
      reflection: average_time(Map.get(by_type, :reflection, [])),
      total: average_time(timing_events)
    }
  end

  @doc """
  Calculate cognitive load score.

  Higher scores indicate more cognitive effort.
  Based on working memory utilization and processing time.
  """
  def cognitive_load(wm_utilization, processing_time, complexity) do
    # Normalize components
    wm_factor = min(1.0, wm_utilization)
    time_factor = min(1.0, processing_time / 5.0)  # 5 seconds as max
    complexity_factor = min(1.0, complexity / 10.0)  # 10 as max complexity

    # Weighted average
    (wm_factor * 0.4) + (time_factor * 0.3) + (complexity_factor * 0.3)
  end

  # Private Functions

  defp average_time([]), do: 0.0
  defp average_time(events) do
    times = Enum.map(events, & &1.time)
    Enum.sum(times) / length(times)
  end

  defp correlation([], _), do: 0.0
  defp correlation(_, []), do: 0.0
  defp correlation(xs, ys) when length(xs) != length(ys), do: 0.0
  defp correlation(xs, ys) do
    n = length(xs)
    sum_x = Enum.sum(xs)
    sum_y = Enum.sum(ys)
    sum_xy = Enum.zip(xs, ys) |> Enum.reduce(0, fn {x, y}, acc -> acc + x * y end)
    sum_x2 = Enum.reduce(xs, 0, fn x, acc -> acc + x * x end)
    sum_y2 = Enum.reduce(ys, 0, fn y, acc -> acc + y * y end)

    numerator = n * sum_xy - sum_x * sum_y
    denominator = :math.sqrt((n * sum_x2 - sum_x * sum_x) * (n * sum_y2 - sum_y * sum_y))

    if denominator == 0, do: 0.0, else: numerator / denominator
  end
end
