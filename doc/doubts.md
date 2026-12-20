# Doubts of the general review (2026-12-19)

Decided on the conservative side, for the author to check at the end.

## 1. The state of the C driver in `env.atm`

- What: the prelude of `env.atm` keeps C variables that select what the
  driver does next: `ATI_BUSY` (the program is reacting: queue the
  events), `ATI_POPS` and `ATI_TICK` (a popup or the tick is running),
  `ATI_FIRST` (the first call), `ATI_PRIMARY` (the mode), `ATI_QUIT`.
  PORTS.md, section 2, counts a C variable in a prelude as a state
  variable.
- Options: (a) keep them; (b) move the driver to Atmos.
- Choice: (a).
- Why: they live in C callbacks that IUP calls from inside its own loop
  (and from inside a popup's loop), where no Atmos code can run; the
  queue exists because an event cannot be emitted while the program is
  reacting. Moving them needs a way to run Atmos from a C callback,
  which the language has not.

## 2. The timer resumes one round late

- What: with phases (doc/timer-labels.md), nothing awaits the clock
  while the timer is stopped, and the runtime counts no time then; the
  time of the round in which it resumes is lost (10ms of the script;
20ms, and 30ms in 1 of 8 runs under ASAN, before the script was made
to advance only inside a sleep of the primary).
- Options: (a) accept it and update the trace; (b) keep a `:clock`
  awaited in the stopped phase, which is the poll the review removes.
- Choice: (a); `tst/7guis-timer.out` changed in one value, and the study
  keeps the trace of C in `study/timer.out`.
- Why: the difference is below the resolution of the display and the
  phase structure is what the review asks for.

## 3. `iup-net` does not build

- What: `exs/iup-net.atm` uses env-uv, whose `env.atm` is not yet on
  lang 99c2ba4f (`A_STR` in `uva_write`).
- Choice: the suite ran 15 of 16 until env-uv migrated; told env-uv
  (session_011eECoeuP2uc6Uge65NF8uL).
- Resolved: env-uv c3a7509 is on lang 99c2ba4f; `iup-net` passes, plain
  and ASAN (16/16).

## 4. `iup-net` changed without a build

- What: step 3 (IDIOMS `await-statement`) moved an `await` out of a
  `print` in `exs/iup-net.atm`, which cannot be built until env-uv
  migrates (item 3).
- Choice: kept; the change is local and mechanical.
- Resolved: built and passed with env-uv c3a7509.

## 5. The idioms of the local `.claude/plans/IDIOMS.md`

- What: the local file keeps the rules of this repository as they were
  decided (some with forms of older langs, e.g. `[h=...]`); lang's
  IDIOMS.md is the reference.
- Choice: not rewritten; the code follows lang's IDIOMS.md
  (`make test-idioms`: 0 hits).
