# lex-interoception

**Level 3 Leaf Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-agentic/CLAUDE.md`
- **Gem**: `lex-interoception`
- **Version**: `0.1.0`
- **Namespace**: `Legion::Extensions::Interoception`

## Purpose

Visceral "body sense" for LegionIO agents. Monitors nine system vital channels (cpu_load, memory_pressure, queue_depth, response_latency, error_rate, connection_health, disk_usage, thread_count, gc_pressure) via EMA smoothing and detects deviations from baseline. Builds somatic markers — learned biases for or against specific actions based on historical vital signatures — and exposes a body budget summary consumed by other subsystems.

## Gem Info

- **Require path**: `legion/extensions/interoception`
- **Ruby**: >= 3.4
- **License**: MIT
- **Registers with**: `Legion::Extensions::Core`

## File Structure

```
lib/legion/extensions/interoception/
  version.rb
  helpers/
    constants.rb        # Vital channels, EMA alpha, deviation threshold, marker constants
    somatic_marker.rb   # SomaticMarker value object
    body_budget.rb      # BodyBudget store + vital tracking + marker registry
  actors/
    decay.rb            # Marker decay actor
  runners/
    interoception.rb    # Runner module

spec/
  legion/extensions/interoception/
    helpers/
      constants_spec.rb
      somatic_marker_spec.rb
      body_budget_spec.rb
    actors/decay_spec.rb
    runners/interoception_spec.rb
  spec_helper.rb
```

## Key Constants

```ruby
VITAL_CHANNELS = %i[
  cpu_load memory_pressure queue_depth response_latency error_rate
  connection_health disk_usage thread_count gc_pressure
]

VITAL_ALPHA          = 0.15   # EMA smoothing factor for vital signals
DEVIATION_THRESHOLD  = 0.2    # absolute deviation from baseline to flag
MAX_MARKERS          = 200    # somatic marker cap
MARKER_DECAY         = 0.02   # strength decrement per decay tick

BODY_BUDGET_LABELS = {
  (0.8..)     => :thriving,
  (0.6...0.8) => :healthy,
  (0.4...0.6) => :strained,
  (0.2...0.4) => :stressed,
  (..0.2)     => :critical
}

VITAL_LABELS # :normal / :elevated / :high / :critical per channel
```

Inverted channels (high value = bad): cpu_load, memory_pressure, queue_depth, response_latency, error_rate, disk_usage, gc_pressure.
Non-inverted (high value = good): connection_health, thread_count.

## Helpers

### `Helpers::SomaticMarker` (class)

A learned bias for or against a specific action based on historical vital signatures.

| Attribute | Type | Description |
|---|---|---|
| `id` | String (UUID) | unique identifier |
| `action` | Symbol | the action this marker is associated with |
| `valence` | Symbol | :approach / :avoid / :neutral |
| `strength` | Float (0..1) | bias intensity |
| `activations` | Integer | how many times this marker has been reinforced |

Key methods:
- `bias_for(action)` — returns strength if action matches, 0.0 otherwise
- `reinforce` — increments strength by 0.1 (capped at 1.0)
- `decay` — decrements strength by MARKER_DECAY; returns false if below 0.05
- `faded?` — strength < 0.05
- `label` — :approach / :avoid / :neutral

### `Helpers::BodyBudget` (class)

Central vital monitor and somatic marker registry.

| Method | Description |
|---|---|
| `report_vital(channel:, value:)` | EMA-smoothed vital update; tracks baseline and current value |
| `deviation_for(channel)` | absolute delta from baseline for a channel |
| `vital_label(channel)` | :normal / :elevated / :high / :critical for a channel |
| `create_marker(action:, valence:, strength:)` | creates somatic marker; enforces MAX_MARKERS |
| `bias_for_action(action)` | sums all marker biases for an action; returns net approach/avoid/neutral |
| `decay_markers` | decrements all marker strengths; removes faded markers; returns count removed |

## Actors

**`Actors::Decay`** — fires periodically, calls `update_interoception` on the runner to decay somatic markers.

## Runners

Module: `Legion::Extensions::Interoception::Runners::Interoception`

Private state: `@budget` (memoized `BodyBudget` instance).

| Runner Method | Parameters | Description |
|---|---|---|
| `report_vital` | `channel:, value:` | Report a single vital channel reading |
| `create_somatic_marker` | `action:, valence:, strength: 0.5` | Create a new somatic marker |
| `query_bias` | `action:` | Get net approach/avoid/neutral bias for an action |
| `reinforce_somatic` | `action:, valence:` | Reinforce existing markers matching action+valence |
| `deviating_vitals` | (none) | List channels currently above DEVIATION_THRESHOLD |
| `body_status` | (none) | All vitals with labels, body budget score, deviating channels |
| `update_interoception` | `tick_results: {}` | Extract vital readings from tick_results; decay markers |
| `interoception_stats` | (none) | Vital count, marker count, body budget label, deviating channel count |

`update_interoception` extracts vitals from tick_results:
- cpu_load from tick timing elapsed ratio
- queue_depth from transport queue stats
- error_rate from recent task failure counts

## Integration Points

- **lex-tick**: `update_interoception` is called in the sensory/gut-instinct phases with tick_results to update vital readings.
- **lex-emotion**: somatic markers are the visceral component underlying gut instinct; lex-emotion surfaces the valence, interoception provides the body-level signal.
- **lex-homeostasis**: interoception body budget score feeds into homeostasis as the `cognitive_load` or related observation.
- **lex-inhibition**: approach/avoid markers bias action selection and can trigger impulse auto-detection.
- **lex-metacognition**: `Interoception` is listed under `:perception` capability category.

## Development Notes

- EMA baseline: the first reported value for a channel becomes the baseline. Subsequent values smooth toward it. `VITAL_ALPHA = 0.15` is deliberately low for slow adaptation.
- Inverted vs non-inverted channels: `deviation_for` and `vital_label` account for inversion — for inverted channels, high values produce high deviation scores. The inversion list is hardcoded in `BodyBudget`.
- `bias_for_action` sums all markers for the action regardless of their age. Faded markers (strength < 0.05) are removed during `decay_markers` and do not contribute to future queries.
- `create_marker` does not prevent duplicate action+valence markers. Multiple reinforce cycles on overlapping markers accumulate additively.
- The decay actor firing interval is not specified in constants; check the actor file for the interval.
