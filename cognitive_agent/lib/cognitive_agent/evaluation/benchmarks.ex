defmodule CognitiveAgent.Evaluation.Benchmarks do
  @moduledoc """
  Benchmark experiments for evaluating cognitive agent performance.

  Each benchmark is based on established cognitive science paradigms:

  1. **Attentional Blink** (Raymond et al., 1992): Tests temporal limits of attention
  2. **Change Detection** (Rensink et al., 1997): Tests visual awareness capacity
  3. **Serial Position Effect** (Murdock, 1962): Tests memory encoding/retrieval
  4. **Stroop Interference** (Stroop, 1935): Tests attentional control
  5. **Workspace Ignition** (Dehaene et al., 2011): Tests conscious access
  6. **Metacognitive Monitoring** (Flavell, 1979): Tests self-assessment accuracy

  ## Usage

      results = Benchmarks.run_all(agent)
      Benchmarks.generate_report(results)
  """

  alias CognitiveAgent.Evaluation.Metrics

  @doc """
  Run all benchmark experiments.

  Returns a map of benchmark results with metrics.
  """
  def run_all(agent, opts \\ []) do
    iterations = Keyword.get(opts, :iterations, 50)

    %{
      attentional_blink: attentional_blink_benchmark(agent, iterations),
      change_detection: change_detection_benchmark(agent, iterations),
      serial_position: serial_position_benchmark(agent, iterations),
      stroop_interference: stroop_interference_benchmark(agent, iterations),
      workspace_ignition: workspace_ignition_benchmark(agent, iterations),
      metacognitive_monitoring: metacognitive_monitoring_benchmark(agent, iterations),
      memory_consolidation: memory_consolidation_benchmark(agent, iterations),
      processing_latency: processing_latency_benchmark(agent, iterations)
    }
  end

  @doc """
  Benchmark 1: Attentional Blink

  Based on Raymond et al. (1992). Tests the temporal limitations of attention.
  When two targets are presented in rapid succession (~200-500ms apart),
  the second target is often missed ("blink").

  We simulate this by presenting stimuli in rapid succession and measuring
  detection rates at different temporal separations.
  """
  def attentional_blink_benchmark(agent, iterations) do
    separations = [100, 200, 300, 400, 500, 700, 1000]  # milliseconds

    results = Enum.map(separations, fn separation ->
      trials = Enum.map(1..iterations, fn _ ->
        # Present first target
        t1 = "TARGET_#{:rand.uniform(1000)}"
        CognitiveAgent.perceive(agent, t1, salience: 0.9)

        # Wait separation time (simulated)
        Process.sleep(div(separation, 100))

        # Present second target
        t2 = "TARGET_#{:rand.uniform(1000)}"
        result = CognitiveAgent.perceive(agent, t2, salience: 0.9)

        # Check if second target was detected
        detected = result.attention == :captured || result.attention == :focused

        %{
          separation: separation,
          target1: t1,
          target2: t2,
          detected: detected,
          response_time: result[:response_time] || 0
        }
      end)

      detection_rate = Enum.count(trials, & &1.detected) / length(trials)

      %{
        separation_ms: separation,
        detection_rate: detection_rate,
        trials: length(trials)
      }
    end)

    # Find the "blink" window (where detection drops below 50%)
    blink_window = results
    |> Enum.filter(&(&1.detection_rate < 0.5))
    |> Enum.map(& &1.separation_ms)

    %{
      name: "Attentional Blink",
      reference: "Raymond et al. (1992)",
      results: results,
      blink_window: blink_window,
      theoretical_prediction: "Detection should drop at 200-500ms separation",
      metric: :attention_capture_rate
    }
  end

  @doc """
  Benchmark 2: Change Detection (Change Blindness)

  Based on Rensink et al. (1997). Tests capacity of visual awareness.
  When a change occurs during a visual disruption, observers often fail to detect it.

  We simulate this by modifying working memory contents and checking if changes are noticed.
  """
  def change_detection_benchmark(agent, iterations) do
    set_sizes = [2, 4, 6, 8, 10]  # Number of items

    results = Enum.map(set_sizes, fn set_size ->
      trials = Enum.map(1..iterations, fn _ ->
        # Create initial set of items
        items = Enum.map(1..set_size, fn i -> "ITEM_#{i}_#{:rand.uniform(1000)}" end)

        # Store in working memory
        Enum.each(items, fn item ->
          CognitiveAgent.Memory.WorkingMemory.store(agent.working_memory, item, 0.5)
        end)

        # Introduce a change (modify one item)
        changed_index = :rand.uniform(set_size) - 1
        original = Enum.at(items, changed_index)
        changed = "CHANGED_#{:rand.uniform(1000)}"

        # Simulate disruption (brief clear and reload)
        CognitiveAgent.Memory.WorkingMemory.clear(agent.working_memory)
        modified_items = List.replace_at(items, changed_index, changed)
        Enum.each(modified_items, fn item ->
          CognitiveAgent.Memory.WorkingMemory.store(agent.working_memory, item, 0.5)
        end)

        # Test if change is detected (via recall)
        recalled = CognitiveAgent.recall(agent, original)
        detected = length(recalled.long_term) == 0  # Should not find original

        %{
          set_size: set_size,
          original: original,
          changed: changed,
          detected: detected
        }
      end)

      detection_rate = Enum.count(trials, & &1.detected) / length(trials)

      %{
        set_size: set_size,
        detection_rate: detection_rate,
        trials: length(trials)
      }
    end)

    # Calculate capacity estimate (Cowan's K)
    k_estimates = Enum.map(results, fn r ->
      r.set_size * r.detection_rate
    end)
    avg_k = Enum.sum(k_estimates) / length(k_estimates)

    %{
      name: "Change Detection",
      reference: "Rensink et al. (1997)",
      results: results,
      capacity_estimate_k: avg_k,
      theoretical_prediction: "K should be approximately 3-5 items",
      metric: :working_memory_capacity
    }
  end

  @doc """
  Benchmark 3: Serial Position Effect

  Based on Murdock (1962). Tests memory encoding and retrieval.
  Items at the beginning (primacy) and end (recency) of a list
  are better remembered than items in the middle.
  """
  def serial_position_benchmark(agent, iterations) do
    list_lengths = [5, 7, 10, 15]

    results = Enum.map(list_lengths, fn list_length ->
      trials = Enum.map(1..iterations, fn _ ->
        # Generate list of items
        items = Enum.map(1..list_length, fn i -> "SERIAL_#{i}_#{:rand.uniform(1000)}" end)

        # Present items sequentially
        Enum.each(items, fn item ->
          CognitiveAgent.perceive(agent, item, salience: 0.5)
          Process.sleep(10)  # Brief delay between items
        end)

        # Test recall for each position
        recall_results = Enum.with_index(items, fn item, position ->
          recalled = CognitiveAgent.recall(agent, item)
          remembered = length(recalled.long_term) > 0 || length(recalled.episodic) > 0

          %{
            position: position,
            item: item,
            remembered: remembered
          }
        end)

        recall_results
      end)

      # Average recall by position
      position_recall = Enum.map(0..(list_length - 1), fn pos ->
        recalls_at_pos = Enum.map(trials, fn trial ->
          if Enum.at(trial, pos).remembered, do: 1, else: 0
        end)
        avg = Enum.sum(recalls_at_pos) / length(recalls_at_pos)
        %{position: pos, recall_rate: avg}
      end)

      %{
        list_length: list_length,
        position_recall: position_recall,
        trials: length(trials)
      }
    end)

    # Check for primacy and recency effects
    primacy_effects = Enum.map(results, fn r ->
      first_3 = Enum.take(r.position_recall, 3)
      avg_first = Enum.sum(Enum.map(first_3, & &1.recall_rate)) / 3
      %{list_length: r.list_length, primacy: avg_first}
    end)

    recency_effects = Enum.map(results, fn r ->
      last_3 = Enum.take(r.position_recall, -3)
      avg_last = Enum.sum(Enum.map(last_3, & &1.recall_rate)) / 3
      %{list_length: r.list_length, recency: avg_last}
    end)

    %{
      name: "Serial Position Effect",
      reference: "Murdock (1962)",
      results: results,
      primacy_effects: primacy_effects,
      recency_effects: recency_effects,
      theoretical_prediction: "Primacy and recency should show higher recall",
      metric: :memory_encoding
    }
  end

  @doc """
  Benchmark 4: Stroop Interference

  Based on Stroop (1935). Tests attentional control and interference.
  When task-relevant and task-irrelevant information conflict,
  processing is slower and less accurate.

  We simulate this with conflicting salience signals.
  """
  def stroop_interference_benchmark(agent, iterations) do
    conditions = [
      %{name: "congruent", word_salience: 0.8, color_salience: 0.8, conflict: false},
      %{name: "incongruent", word_salience: 0.8, color_salience: 0.2, conflict: true},
      %{name: "neutral", word_salience: 0.5, color_salience: 0.5, conflict: false}
    ]

    results = Enum.map(conditions, fn condition ->
      trials = Enum.map(1..iterations, fn _ ->
        # Present stimulus with conflicting or congruent information
        stimulus = if condition.conflict do
          "DANGER_safety"  # Conflicting signals
        else
          "DANGER_warning"  # Congruent signals
        end

        start_time = System.monotonic_time(:millisecond)
        result = CognitiveAgent.perceive(agent, stimulus, salience: condition.word_salience)
        end_time = System.monotonic_time(:millisecond)

        response_time = end_time - start_time

        %{
          condition: condition.name,
          stimulus: stimulus,
          response_time: response_time,
          salience: result.salience,
          captured: result.attention == :captured || result.attention == :focused
        }
      end)

      avg_response = Enum.sum(Enum.map(trials, & &1.response_time)) / length(trials)
      capture_rate = Enum.count(trials, & &1.captured) / length(trials)

      %{
        condition: condition.name,
        avg_response_time: avg_response,
        capture_rate: capture_rate,
        conflict: condition.conflict,
        trials: length(trials)
      }
    end)

    # Calculate interference effect
    congruent = Enum.find(results, &(&1.condition == "congruent"))
    incongruent = Enum.find(results, &(&1.condition == "incongruent"))

    interference_effect = if congruent && incongruent do
      incongruent.avg_response_time - congruent.avg_response_time
    else
      0
    end

    %{
      name: "Stroop Interference",
      reference: "Stroop (1935)",
      results: results,
      interference_effect_ms: interference_effect,
      theoretical_prediction: "Incongruent should be slower than congruent",
      metric: :attentional_control
    }
  end

  @doc """
  Benchmark 5: Workspace Ignition

  Based on Dehaene et al. (2011). Tests conscious access via global workspace.
  When a stimulus crosses the threshold for consciousness,
  it should be broadcast globally ("ignition").
  """
  def workspace_ignition_benchmark(agent, iterations) do
    salience_levels = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]

    results = Enum.map(salience_levels, fn salience ->
      trials = Enum.map(1..iterations, fn _ ->
        stimulus = "STIMULUS_#{:rand.uniform(1000)}"
        result = CognitiveAgent.perceive(agent, stimulus, salience: salience)

        # Check if it entered workspace (conscious)
        conscious = result.workspace == :entered

        %{
          salience: salience,
          conscious: conscious,
          stimulus: stimulus
        }
      end)

      ignition_rate = Enum.count(trials, & &1.conscious) / length(trials)

      %{
        salience: salience,
        ignition_rate: ignition_rate,
        trials: length(trials)
      }
    end)

    # Find ignition threshold (where ignition_rate crosses 50%)
    threshold = results
    |> Enum.find(fn r -> r.ignition_rate >= 0.5 end)
    |> case do
      nil -> 1.0
      r -> r.salience
    end

    %{
      name: "Workspace Ignition",
      reference: "Dehaene et al. (2011)",
      results: results,
      ignition_threshold: threshold,
      theoretical_prediction: "Sharp transition around threshold",
      metric: :conscious_access
    }
  end

  @doc """
  Benchmark 6: Metacognitive Monitoring

  Based on Flavell (1979). Tests accuracy of self-assessment.
  The agent should accurately predict its own performance.
  """
  def metacognitive_monitoring_benchmark(agent, iterations) do
    tasks = [
      %{type: :easy, complexity: 2, expected_accuracy: 0.9},
      %{type: :medium, complexity: 5, expected_accuracy: 0.7},
      %{type: :hard, complexity: 8, expected_accuracy: 0.5}
    ]

    results = Enum.map(tasks, fn task ->
      trials = Enum.map(1..iterations, fn _ ->
        # Get confidence estimate before task
        confidence_result = CognitiveAgent.Metacognition.estimate_confidence(
          agent.metacognition,
          "task_#{task.type}",
          %{type: task.type, complexity: task.complexity}
        )

        # Perform task (simplified)
        actual_success = :rand.uniform() < task.expected_accuracy

        %{
          task_type: task.type,
          confidence: confidence_result.confidence,
          actual_outcome: if(actual_success, do: 1.0, else: 0.0),
          complexity: task.complexity
        }
      end)

      avg_confidence = Enum.sum(Enum.map(trials, & &1.confidence)) / length(trials)
      actual_accuracy = Enum.sum(Enum.map(trials, & &1.actual_outcome)) / length(trials)

      %{
        task_type: task.type,
        avg_confidence: avg_confidence,
        actual_accuracy: actual_accuracy,
        calibration_error: abs(avg_confidence - actual_accuracy),
        trials: length(trials)
      }
    end)

    # Calculate overall calibration
    all_confidences = Enum.flat_map(results, fn r ->
      Enum.map(1..r.trials, fn _ -> r.avg_confidence end)
    end)
    all_outcomes = Enum.flat_map(results, fn r ->
      Enum.map(1..r.trials, fn _ -> r.actual_accuracy end)
    end)

    calibration = Metrics.metacognitive_accuracy(
      Enum.zip_with(all_confidences, all_outcomes, fn c, o ->
        %{confidence: c, actual_outcome: o, strategy_appropriate: true}
      end)
    )

    %{
      name: "Metacognitive Monitoring",
      reference: "Flavell (1979)",
      results: results,
      calibration: calibration,
      theoretical_prediction: "Confidence should track accuracy",
      metric: :metacognitive_accuracy
    }
  end

  @doc """
  Benchmark 7: Memory Consolidation

  Based on Ebbinghaus (1885). Tests the forgetting curve and consolidation.
  Memories should decay over time without rehearsal.
  """
  def memory_consolidation_benchmark(agent, iterations) do
    delays = [0, 100, 500, 1000, 5000]  # milliseconds

    results = Enum.map(delays, fn delay ->
      trials = Enum.map(1..iterations, fn _ ->
        # Store a memory
        item = "MEMORY_#{:rand.uniform(1000)}"
        {:ok, _id} = CognitiveAgent.remember(agent, item, category: "test")

        # Wait delay
        Process.sleep(delay)

        # Test recall
        recalled = CognitiveAgent.recall(agent, item)
        remembered = length(recalled.long_term) > 0

        %{
          item: item,
          delay: delay,
          remembered: remembered
        }
      end)

      retention_rate = Enum.count(trials, & &1.remembered) / length(trials)

      %{
        delay_ms: delay,
        retention_rate: retention_rate,
        trials: length(trials)
      }
    end)

    # Fit forgetting curve (simplified exponential decay)
    # R = e^(-t/S) where S is stability
    forgetting_curve = Enum.map(results, fn r ->
      %{delay: r.delay_ms, retention: r.retention_rate}
    end)

    %{
      name: "Memory Consolidation",
      reference: "Ebbinghaus (1885)",
      results: results,
      forgetting_curve: forgetting_curve,
      theoretical_prediction: "Exponential decay without rehearsal",
      metric: :memory_retention
    }
  end

  @doc """
  Benchmark 8: Processing Latency

  Measures end-to-end processing time for different cognitive operations.
  """
  def processing_latency_benchmark(agent, iterations) do
    operations = [:perceive, :think, :recall, :reflect]

    results = Enum.map(operations, fn op ->
      times = Enum.map(1..iterations, fn _ ->
        start = System.monotonic_time(:millisecond)

        case op do
          :perceive ->
            CognitiveAgent.perceive(agent, "latency_test_#{:rand.uniform(1000)}")
          :think ->
            CognitiveAgent.think(agent, "latency_test_#{:rand.uniform(1000)}")
          :recall ->
            CognitiveAgent.recall(agent, "latency_test")
          :reflect ->
            CognitiveAgent.reflect(agent)
        end

        System.monotonic_time(:millisecond) - start
      end)

      avg = Enum.sum(times) / length(times)
      min = Enum.min(times)
      max = Enum.max(times)
      std = standard_deviation(times)

      %{
        operation: op,
        avg_ms: avg,
        min_ms: min,
        max_ms: max,
        std_ms: std,
        trials: length(times)
      }
    end)

    %{
      name: "Processing Latency",
      reference: "N/A (system performance)",
      results: results,
      metric: :processing_speed
    }
  end

  # Private Functions

  defp standard_deviation([]), do: 0.0
  defp standard_deviation(values) do
    mean = Enum.sum(values) / length(values)
    variance = Enum.sum(Enum.map(values, fn x -> (x - mean) * (x - mean) end)) / length(values)
    :math.sqrt(variance)
  end
end
