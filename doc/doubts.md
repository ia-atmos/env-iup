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

## 6. The name of a function in a formula (atmos-deep, 2026-12-21)

- What: the decision of atmos-deep (lang `261221-deep-pack.md`) lists
  `exs/7guis/cells.atm` lines 24 and 121 as names built as text and then
  made tags. Line 24 was the id of a cell, `:B3`, built from its column
  and row: it is now the number `row*26 + col` (the name of the control,
  `B3`, stays a text for the scripts of the tests). Line 121 is the name
  of a function in a formula (`sum`, `add`), a word that the user types.
- Options: (a) keep `funcs@(to.tag(name, :name))`, with its guard for
  an empty name; (b) keep the functions in a vector of `[name, f]` and
  search the word with `??` (a name searched in a table of names, S4).
- Choice: (a).
- Why: the word comes from outside, from the text of the formula; the
  rule "the tag is born where the word enters" holds there, and that is
  where it is converted, once. The guard stays because `to.tag` raises on
  an empty word (the author, "Restringir", 2026-12-10).
- Confirmed by the author (2026-12-21): "Fica como está".
