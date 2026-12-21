# The phases of a cell (7GUIs, task 7)

`exs/7guis/cells.atm`. Written in the general review of 2026-12-19
(PORTS.md, section 0; rule 3A suspended: the author reads it at the end).

Before: a global `focus` held the id of the cell being edited, set by
the double click and cleared at the loss of the focus, and `show(id)`
compared with it so as not to overwrite the text that the user edits.

## Transitions

| From | Event | To |
|------|-------|----|
| `::idle::` | `@h :mouse.button.dn &[button=:left, status=[double=true]]` | `::editing::` (the field shows the formula) |
| `::editing::` | `@h :focus &[focus=false]` | `::saving::` |
| `::saving::` | (none: the formula is stored, a formula task is spawned or the value emitted) | `::idle::` |

`show(id)` reads the phase of the cell instead of the variable:
`cts[id] ?? ::editing::`.

## Skeleton

```
task Cell (id, h) {
    loop {
        ::idle::
        await @h :mouse.button.dn &[button=:left, status=[double=true]]
        ::editing::
        ...                         ;; writable, shows the formula
        await @h :focus &[focus=false]
        ::saving::
        ...                         ;; read-only, the new formula
    }
}
```

One task per cell, in the pool `cells`; `cts` maps the id to it.
