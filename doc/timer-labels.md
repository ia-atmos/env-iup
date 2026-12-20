# The phases of the timer (7GUIs, task 4)

`exs/7guis/timer.atm`. Written in the general review of 2026-12-19
(PORTS.md, section 0; rule 3A suspended: the author reads it at the end).

Before: one loop over `:clock` that tested `elapsed < duration` at each
tick, and added the time only then: the phase "running or stopped" was
read from the data at every tick.

## Transitions

| From | Event | To |
|------|-------|----|
| `::running::` | a tick, `elapsed >= duration` | `::stopped::` |
| `::stopped::` | `:duration`, `elapsed < duration` | `::running::` |
| any | `@rst :action` (reset) | `::running::`, `elapsed = 0` |
| any | `@dlg :close` | end |

The slider sets `duration` in a branch of its own, in any phase, and
emits `:duration`, which only `::stopped::` awaits.

## Skeleton

```
watching @dlg :close {
    par {
        loop on @sld :value { set duration = ... ; emit :duration }
    } with {
        loop {
            watching @rst :action {
                loop {
                    ::running::
                    loop dt on :clock { until elapsed >= duration ; ... }
                    ::stopped::
                    loop { await :duration ; until elapsed < duration }
                }
            }
            set elapsed = 0
        }
    }
}
```

`elapsed` and `duration` stay: they are data, shown by the label and the
gauge.

Difference from before: nothing awaits the clock in `::stopped::`, so the
time of the round in which the timer resumes is not counted. Under the
script of the test, the gauge at 5s reads 0.6650 instead of 0.6667 (10ms of
virtual time); the C version of the study keeps the old trace
(`study/timer.out`).
