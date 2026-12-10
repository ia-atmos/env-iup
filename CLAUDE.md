# env-iup

The IUP environment of Atmos. Plan and pending items: `.claude/plans/`
(`TODO.md` keeps the index `#N`; `IDIOMS.md` the rules of the author on
the code).

## Replies to the author (the author, 2026-12-10, atmos#206)

- Much shorter replies and progress messages: the outcome first, in a
  few lines; no recap of what he already knows.
- What is pending on him goes in **bold**, so it stands out: a question,
  a decision, an approval.
- Tables only for facts that are a list; no long explanations unless he
  asks ("explique").
- Reply in Portuguese; documents, commits and code in English.

## Work

- Commits straight to `main`, small, pushed as you go; no other branch,
  no pull request.
- `tst/run.sh` (plain, then `--asan`) and `study/run.sh` pass before a
  commit; the compiler is `../lang` (`ia-atmos/lang`, `main`).
