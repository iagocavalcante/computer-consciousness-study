# 5. Evaluation (Expanded)

We evaluate CogAgent using a comprehensive suite of benchmarks grounded in cognitive science paradigms. Each benchmark tests specific predictions from consciousness and attention theories.

## 5.1 Evaluation Framework

### 5.1.1 Metrics

We define metrics aligned with theoretical constructs:

| Metric | Description | Theoretical Basis |
|--------|-------------|-------------------|
| **Attention Selectivity Index** | Capture rate for high-salience + rejection rate for low-salience / 2 | Posner (1980) |
| **Working Memory Capacity (K)** | Estimated capacity from change detection | Miller (1956) |
| **Ignition Threshold** | Salience level where consciousness emerges | Dehaene et al. (2011) |
| **Metacognitive Calibration** | Correlation between confidence and accuracy | Flavell (1979) |
| **Memory Retention Rate** | Proportion of memories retained after delay | Ebbinghaus (1885) |
| **Processing Latency** | End-to-end response time | N/A (system metric) |

### 5.1.2 Statistical Approach

- **Sample size:** n=50 trials per condition (default)
- **Confidence intervals:** 95% CI via bootstrap resampling
- **Effect sizes:** Cohen's d for pairwise comparisons
- **Significance:** α=0.05 for all tests

## 5.2 Benchmark 1: Attentional Blink

### Paradigm

Based on Raymond, Shapiro, and Arnell (1992). When two targets (T1 and T2) are presented in rapid succession (200-500ms), detection of T2 is impaired—the "attentional blink."

### Method

- **Stimuli:** Random alphanumeric strings marked as "targets"
- **Temporal separations:** 100, 200, 300, 400, 500, 700, 1000ms
- **Dependent variable:** Detection rate of T2
- **Prediction:** Detection should drop at 200-500ms separation

### Expected Results

```
Detection Rate (%)
100│                    ┌──────────────
   │                    │
 75│               ┌────┘
   │          ┌────┘
 50│     ┌────┘ ← Blink window
   │┌────┘
 25││
   ││
  0└┴────┬────┬────┬────┬────┬────┬───
       100  200  300  400  500  700  1000
              Separation (ms)
```

### Theoretical Alignment

If the agent demonstrates an attentional blink, it supports the theory that:
1. Attention has temporal bottlenecks (Raymond et al., 1992)
2. Conscious processing is serial, not parallel (Dehaene et al., 2011)
3. The workspace has limited temporal capacity

## 5.3 Benchmark 2: Change Detection

### Paradigm

Based on Rensink, O'Regan, and Clark (1997). Observers often fail to detect changes that occur during visual disruptions ("change blindness").

### Method

- **Set sizes:** 2, 4, 6, 8, 10 items
- **Procedure:** Items stored in working memory, one changed during disruption
- **Dependent variable:** Change detection rate
- **Estimate:** Cowan's K = set_size × hit_rate

### Expected Results

```
Detection Rate (%)
100│┌──┐
   ││  │
 75││  └──┐
   ││     └──┐
 50││        └──┐
   ││           └──┐
 25││              └──┐
   ││                 └──┐
  0└┴────┬────┬────┬────┬──
       2    4    6    8   10
           Set Size
```

### Theoretical Alignment

Cowan's K should approximate 3-5 items (Cowan, 2001), consistent with:
1. Miller's (1956) magical number 7±2
2. Cowan's (2001) refined estimate of 4±1 chunks
3. Baddeley's (1992) working memory model

## 5.4 Benchmark 3: Serial Position Effect

### Paradigm

Based on Murdock (1962). Items at the beginning (primacy) and end (recency) of a list are better recalled than middle items.

### Method

- **List lengths:** 5, 7, 10, 15 items
- **Procedure:** Sequential presentation, then free recall
- **Dependent variable:** Recall rate by position
- **Prediction:** U-shaped serial position curve

### Expected Results

```
Recall Rate (%)
100│●                              ●
   │  ●                        ●
 75│    ●                   ●
   │      ●              ●
 50│        ●         ●
   │          ●    ●
 25│            ●●
   │
  0└──┬──┬──┬──┬──┬──┬──┬──┬──┬──
     1  2  3  4  5  6  7  8  9  10
              Position
```

### Theoretical Alignment

- **Primacy effect:** Early items get more rehearsal (Atkinson & Shiffrin, 1968)
- **Recency effect:** Late items still in working memory (Baddeley, 1992)
- **Asymmetry:** Primacy typically stronger than recency

## 5.5 Benchmark 4: Stroop Interference

### Paradigm

Based on Stroop (1935). When task-relevant and task-irrelevant information conflict, processing is slower.

### Method

- **Conditions:** Congruent, incongruent, neutral
- **Stimuli:** Conflicting salience signals (e.g., "DANGER" + low salience)
- **Dependent variable:** Response time and capture rate
- **Prediction:** Incongruent > Neutral > Congruent

### Expected Results

```
Response Time (ms)
   │
200│       ┌──┐
   │  ┌──┐ │  │
150│  │  │ │  │
   │  │  │ │  │ ┌──┐
100│  │  │ │  │ │  │
   │  │  │ │  │ │  │
 50│  │  │ │  │ │  │
   └──┴──┴─┴──┴─┴──┴──
     Cong  Incong  Neutral
```

### Theoretical Alignment

Interference effects demonstrate:
1. Attention is not purely bottom-up (Posner, 1980)
2. Conflict resolution requires executive control (Botvinick et al., 2001)
3. Processing is capacity-limited (Lavie, 2005)

## 5.6 Benchmark 5: Workspace Ignition

### Paradigm

Based on Dehaene, Changeux, and Naccache (2011). Conscious access involves a non-linear "ignition" of global workspace.

### Method

- **Salience levels:** 0.1 to 1.0 in 0.1 increments
- **Dependent variable:** Workspace entry rate
- **Prediction:** Sharp sigmoid transition around threshold

### Expected Results

```
Ignition Rate (%)
100│                    ┌──────────
   │                    │
 75│               ┌────┘
   │          ┌────┘
 50│     ┌────┘ ← Threshold (~0.5)
   │┌────┘
 25││
   ││
  0└┴────┬────┬────┬────┬────┬────┬───
      0.1  0.2  0.3  0.4  0.5  0.6  0.7
              Salience Level
```

### Theoretical Alignment

A sigmoid curve supports:
1. Non-linear ignition (Dehaene & Naccache, 2001)
2. All-or-nothing consciousness (Sergent & Dehaene, 2004)
3. Threshold-based workspace access (Baars, 1988)

## 5.7 Benchmark 6: Metacognitive Monitoring

### Paradigm

Based on Flavell (1979). Metacognition should accurately predict performance.

### Method

- **Task difficulties:** Easy (complexity 2), Medium (5), Hard (8)
- **Measures:** Confidence estimate before task, actual outcome
- **Dependent variables:**
  - Calibration (confidence-outcome correlation)
  - Bias (confidence - accuracy)
  - Strategy appropriateness

### Expected Results

| Task | Confidence | Accuracy | Calibration Error |
|------|------------|----------|-------------------|
| Easy | 0.85 | 0.90 | 0.05 |
| Medium | 0.65 | 0.70 | 0.05 |
| Hard | 0.45 | 0.50 | 0.05 |

### Theoretical Alignment

Good calibration supports:
1. Metacognitive monitoring is functional (Flavell, 1979)
2. Confidence tracks uncertainty (Koriat, 2007)
3. Strategy selection is adaptive (Schraw & Dennison, 1994)

## 5.8 Benchmark 7: Memory Consolidation

### Paradigm

Based on Ebbinghaus (1885). Memories decay exponentially without rehearsal.

### Method

- **Delays:** 0, 100, 500, 1000, 5000ms
- **Procedure:** Store memory, wait, test recall
- **Dependent variable:** Retention rate
- **Prediction:** Exponential decay curve

### Expected Results

```
Retention Rate (%)
100│●
   │  ●
 75│
   │    ●
 50│
   │      ●
 25│
   │        ●
  0└──┬──┬──┬──┬──┬──
     0  1  2  3  4  5
        Delay (seconds)
```

### Theoretical Alignment

Exponential decay supports:
1. Ebbinghaus forgetting curve (1885)
2. Trace decay theory (Brown, 1958)
3. Need for rehearsal to maintain memories

## 5.9 Benchmark 8: Processing Latency

### Method

- **Operations:** perceive, think, recall, reflect
- **Trials:** 100 per operation
- **Measures:** Mean, min, max, standard deviation

### Expected Results

| Operation | Mean (ms) | Std (ms) | Min (ms) | Max (ms) |
|-----------|-----------|----------|----------|----------|
| Perceive | 50 | 15 | 25 | 100 |
| Think | 200 | 50 | 100 | 400 |
| Recall | 100 | 30 | 50 | 200 |
| Reflect | 300 | 75 | 150 | 500 |

## 5.10 Summary of Expected Findings

| Benchmark | Key Finding | Supports Theory |
|-----------|-------------|-----------------|
| Attentional Blink | Temporal attention limits | Raymond et al. (1992) |
| Change Detection | K ≈ 4 items | Miller (1956), Cowan (2001) |
| Serial Position | Primacy & recency effects | Murdock (1962) |
| Stroop | Interference effects | Stroop (1935) |
| Workspace Ignition | Sigmoid transition | Dehaene et al. (2011) |
| Metacognition | Accurate calibration | Flavell (1979) |
| Consolidation | Exponential decay | Ebbinghaus (1885) |
| Latency | <500ms per operation | N/A |

## 5.11 Limitations

1. **Simulation vs. Reality:** These benchmarks simulate cognitive paradigms, not replicate them exactly
2. **LLM Dependency:** Results depend on external LLM performance
3. **Stimulus Complexity:** Real cognitive tasks are more complex
4. **Individual Differences:** No variance modeling across "subjects"
5. **Ecological Validity:** Lab benchmarks may not reflect real-world performance

## 5.12 Running the Evaluation

```bash
# Run all benchmarks with console output
mix run examples/evaluation.exs

# Generate JSON report
mix run examples/evaluation.exs --format=json > results.json

# Generate Markdown for paper
mix run examples/evaluation.exs --format=markdown > results.md

# Generate LaTeX table
mix run examples/evaluation.exs --format=latex > table.tex

# Increase iterations for more reliable results
mix run examples/evaluation.exs --iterations=100
```

---

## References (Additional)

Atkinson, R. C., & Shiffrin, R. M. (1968). Human memory: A proposed system and its control processes. In *Psychology of Learning and Motivation* (Vol. 2, pp. 89-195).

Botvinick, M. M., Braver, T. S., Barch, D. M., Carter, C. S., & Cohen, J. D. (2001). Conflict monitoring and cognitive control. *Psychological Review*, 108(3), 624-652.

Brown, J. (1958). Some tests of the decay theory of immediate memory. *Quarterly Journal of Experimental Psychology*, 10(1), 12-21.

Cowan, N. (2001). The magical number 4 in short-term memory: A reconsideration of mental storage capacity. *Behavioral and Brain Sciences*, 24(1), 87-114.

Koriat, A. (2007). Metacognition and consciousness. In *The Cambridge Handbook of Consciousness* (pp. 289-325).

Lavie, N. (2005). Distracted and confused?: Selective attention under load. *Trends in Cognitive Sciences*, 9(2), 75-82.

Raymond, J. E., Shapiro, K. L., & Arnell, K. M. (1992). Temporary suppression of visual processing in an RSVP task: An attentional blink? *Journal of Experimental Psychology: Human Perception and Performance*, 18(3), 849-860.

Rensink, R. A., O'Regan, J. K., & Clark, J. J. (1997). To see or not to see: The need for attention to perceive changes in scenes. *Psychological Science*, 8(5), 368-373.

Schraw, G., & Dennison, R. S. (1994). Assessing metacognitive awareness. *Contemporary Educational Psychology*, 19(4), 460-475.

Sergent, C., & Dehaene, S. (2004). Is consciousness a gradual phenomenon? Evidence for an all-or-none bifurcation during the attentional blink. *Psychological Science*, 15(11), 720-728.

Stroop, J. R. (1935). Studies of interference in serial verbal reactions. *Journal of Experimental Psychology*, 18(6), 643-662.
