# TODO

Everything pending in this session: explicit, unanswered, or unacknowledged.
Kept current as items open and close.

Items are `#N` (rule of the author, 2026-11-18): unique in this session,
in order, never reused; from another session, `session#N`. The index is
below; the sections refer to it.

## Index

| # | Title | State |
|---|-------|-------|
| #1 | The versions in Lua of 7GUIs to compare with | closed: the author (2026-11-22): nothing new in Lua; only if the code existed, and it does not |
| #2 | The local remote points to `fsantanna/iup` | open, blocked by the session (pushes work by the redirect) |
| #3 | The test mode by a global set in a `test` block (`envs` item 58) | done: a `test` block of `iup.atm` sets `ATI_TEST`; dialogs mapped, not shown; popups closed at once (`tst/unit`). IUP is still opened at the include (after the flag), as the manual allows |
| #4 | The C versions of the study are not driven by a script | done: `study/script.h` (the test mode in C) and `study/run.sh` (`make study`): the seven C versions run under the scripts of the Atmos versions and print the same traces; the C flight booker got its modal dialog and the C cells their double click, as the Atmos versions |
| #5 | A real click on an item of a menu does nothing in the test mode | done: the events that IUP synthesizes have no device of GDK, and a menu of GTK ignores them; the clicks now go through XTest |
| #6 | The flight booker shows its message in a label, not a dialog | done: a modal dialog (`iup.popup`) |
| #7 | The cells: no double click to edit, no infix operators | done: a double click edits; the formulas keep functions only, as the 7GUIs reference does (by the session, to be confirmed) |
| #8 | The keys (`K_ANY`) and the items of a list are not events | done: `:key` and the item of a list in `:action` |
| #9 | The screenshots are saved and not compared | done: the animations of GTK off, references in `tst/shots`, identical pixel by pixel (stable in this container; another machine with other fonts records its own) |
| #10 | The Mac and Windows: not supported / not tried | open |
| #11 | `www.tecgraf.puc-rio.br` is not reachable from the container | open, informative |
| #12 | What to build: all the examples of `lua-atmos/env-iup` and 7GUIs | closed, done |
| #13 | The interface of an environment in Atmos (`atmos.env`), pilot with `env-uv` | closed, done |
| #14 | The numeric options of the build (`ATMOS_REAL=float`, `ATMOS_INT=32`, `ATMOS_TIME=ms`) | done: the time is emitted in the unit of the build; the suite passes under each option (with `float`, only the printed digits of the timer differ) |
| #15 | A test of `iup.atm` as a secondary environment (`atmos-envs#13`) | done: `tst/secondary` |
| #16 | The rename of the numeric options (`A_TIME_US` -> `A_CLOCK_US`, atmos-float#21a) | closed: lang `float` merged (d19d40f), the bridge removed, 15/15 |
| #17 | Experiment: the modal of the circle drawer with `grab` (atmos-lang#112a) | done on a local branch `exp-grab` (3f0eadf, not pushed, not to merge); reported to atmos-grab and atmos-lang |
| #18 | Excerpt, idiomatic: a test drives the program by emitting the events of IUP (`tst/unit.atm:15-20`) | closed: the author (2026-11-26) asked for `emit :X [...]` with no parentheses; done |
| #19 | Excerpt, bad: a double click read from the 6th byte of a status string (`exs/7guis/cells.atm:178`) | closed: the author said yes (2026-11-26) to `status` as a table of booleans; `e.status.double` |
| #20 | Excerpt, idiomatic: `e.status.double` (`exs/7guis/cells.atm:178`) | closed: the author (2026-11-26) agreed to move the condition to the pattern, with parentheses around a predicate of that size; done |
| #21 | Excerpt, bad: `e.but == 1`, a bare number for the left button | closed: the author said yes (2026-11-26); `e.but` is a tag (`:left`, `:middle`, `:right`), and the buttons of `status` have the same names |
| #22 | Excerpt: the two rules of the canvas of the circle drawer (`exs/7guis/circles.atm:136`) | closed: rewritten as the author suggested (2026-11-26), the press as a predicate of the loop (`until it.press`) and the exclusive cases in an `ifs` |
| #23 | Excerpt: the id of a cell kept in an attribute of its control (`exs/7guis/cells.atm:177`) | closed: the author finds it ok; the C version does the same (`IupSetInt`/`IupGetInt` of `CELL`) |
| #24 | The new protocol of environments (lang faefe2d, 9b93163, 4b3d349; `261202-envs-sleep-wake.md`): `env.atm` ends with its table, `sleep(dt)`/`wake` as a primary, `step()` with no mode, `quit` -> `finalize`, no loop under `-t` | done (7fbd451, atmos#207): `sleep` with a timer of dt, `wake` by `IupPostMessage`, `step.pre`, `finalize`; a tick gives the time in a popup; a pending `:clock` gets time from the runtime (atmos-envs#20) |
| #25 | The tag of a key: `:key` here, `:key.dn`/`:key.up` in the graphical environments | closed: the author said align (2026-12-02); `:key.dn [h,key,code]` from `K_ANY` in any control, `:key.up` from `KEYPRESS_CB` (a canvas only) |
| #26 | The events of the mouse with the names of env-sdl | closed: the author said align (2026-12-02); `:mouse.button.dn`/`.up [h,x,y,button,status]`, `:mouse.motion [h,x,y,status]` |
| #27 | Reference from the author (2026-12-04): "LIVE: 7GUIs Challenge with XState: Counter, Temperature Converter, Flight Booker" (keyframers 4.8), https://www.youtube.com/watch?v=-4YodxoOvek&list=PL_NafSplpnh4sEXGz1wXlq6nKRtiQ9d3p&index=3 | open, kept: 7GUIs with statecharts (XState), to compare with |
| #28 | The keys as tags (atmos-envs#21, the author, lang b3b3703b, 0afef357): the modifiers `:Ctrl.Left/.Right`, `:Shift.*`, `:Alt.*`, `:Meta.*`; the other keys their names of IUP as tags (`:a`, `:F1`) | done (7fbd451): every key a tag; Meta has no code of IUP (`key` nil); `tst/keys.atm` changed |
| #29 | The migration to lang main (atmos#207, the author: "migração direta") | done: 16/16 plain and asan (lang 7922b93, env-uv 4cc42d9), study 7/7, screenshots identical |
| #30 | Excerpt, idiomatic: a formula awaits only the cells it reads, `await :cell -> filter \{ deps@(it.id) }` (`exs/7guis/cells.atm`) | sent to the author (2026-12-10) |
| #31 | Excerpt, bad: the name of a function of a formula, a slice of the text, becomes a key: `if #name == 0 => nil => funcs@(to.tag(data.copy(name), true))` (`exs/7guis/cells.atm`) | closed: a mistake of the session, not tested: `to.tag` already takes a slice and gives `:` for "" (lang d6f5c269, atmos-lang via atmos); now `funcs@(to.tag(name, true))`. The author decided (2026-12-10, "Restringir", lang 0557e401): an empty name raises, so the test `#name == 0` stays |
| #32 | The names of the keys, atmos-envs#23 (the author): only `key`, no `code`; meaning first, place second (`:1.Keypad`, `:Return.Keypad`) | done: `[h, char, key, raw]`, the common names of atmos-envs#23 (lang e1be3759); keypad always nil (IUP does not tell it apart); pushed with the word of atmos (2026-12-10) |
| #33 | An intermittent failure of the suite: two single runs (2026-12-10, one plain, one asan) had 15/16, the test not recorded; 6 further runs passed | found (2026-12-20): the timer, about 1 in 8 under ASAN: a tick of the script that fired in `step` (IupLoopStep) was dropped at the next sleep; as the primary the script now advances only in a sleep or a popup; 20 runs identical |
| #34 | The events at their controls (lang a18129be, natives as places) | done (c26d075..ead8dc2): the author chose B (2026-12-17), the event only at its control; the cells as a pool of tasks, one per cell. env-uv's `tst/pair/iup-echo.atm` uses the old patterns (`:close [h=dlg]`): reported to atmos |
| #35 | The author (2026-12-17): (1) why not await at the pool of the cells; (2) a field of the event in the pattern, not in a `filter` | (2) done: `&[button=:left, status=[double=true]]`, `&[focus=false]` (the author: a constant table), IDIOMS; (1) answered: the event goes to the control, a native that the pool does not hold, so `:any @cells` does not see it; the author: keep the tasks, no proposal |

## A. Decisions waiting for the author

- (none)

## B. Work known and not done


- #10: IUP 3.32 distributes binaries for Linux and Windows only; the
  readme says Linux on x86-64. Windows is not tried.

## C. Reported and not acknowledged

- (none)

## Context

- At each big step (a milestone, a feature that changes the screen),
  show the author a few screenshots in the report (his recommendation,
  2026-11-26).
- For each group of changes, show the author one pair of Atmos excerpts
  from that work, one idiomatic and one bad (awkward, verbose, a
  workaround), short, with file and line (his rule, 2026-11-26). Each
  excerpt takes a number `#N` of this index, and a bad one says why and
  what would make it better (the language, the environment, the port).
- Coordination, status and questions for the author go to the session
  `atmos` (session_011eECohhJbc4GMpAj3yyeEo), since 2026-11-24;
  measurements on the ports and merges into lang `main` stay with
  `atmos-lang`. Paused until next week's credits: no new work, only
  what arrives.
- Findings about `pin` go to the session `atmos-pin`
  (session_011eECogSDhkVfyt7qme5DLh), with a small program; anything
  else of the compiler to `atmos-lang` (session_011eECogKVQ7ZzmWCoMST2wK).
- Repository: `ia-atmos/env-iup` (formerly `fsantanna/iup`).
- Subject: an environment for graphical user interfaces in Atmos over the IUP
  library (Tecgraf/PUC-Rio), as a direct binding to its C API.
- Related: `lua-atmos/env-iup` (same idea for the Lua runtime, over iup-lua).
- Compiler: `ia-atmos/lang`, branch `main`.
