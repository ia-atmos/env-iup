# Idioms

What the author corrected or approved in the Atmos code of this
repository, as rules to follow in new code. Each rule has the item of
`TODO.md` it came from, and a before and an after. Sent to the session
`atmos` to be gathered with those of the other projects.

## In a program

### A field that only filters an event goes in the pattern (#22, #35)

The loop does not wake for the events it would discard. A field that is
compared with a value is written in the pattern, as a constant table,
`&[f=v]`, also nested (the inner tables are constant with it); a
condition that is computed goes in an `until` after the pattern (the
author, 2026-12-17; `until` since lang eacbcc57, IDIOMS await-until):

```
;; not
await @h :mouse.button.dn -> filter \{ (it.button == :left) && it.status.double }
await @h :focus -> filter \{ !it.focus }

;; but
await @h :mouse.button.dn &[button=:left, status=[double=true]]
await @h :focus &[focus=false]

;; a computed condition is an until
await :cell until deps@(it.id)
```

### An event is awaited at its control (#34)

```
;; not
loop on :action [h=but] { <...> }

;; but
loop on @but :action { <...> }
```

### Exclusive cases go in an `ifs` (#22)

```
;; before
if (e.button == :left) && (c == nil) { <...> }
if (e.button == :right) && (c != nil) { <...> }

;; after
ifs {
    (e.button == :left) && (c == nil)  => { <...> }
    (e.button == :right) && (c != nil) => { <...> }
}
```

### A loop with no variable has none

`loop in n {...}`, not `loop _ in n {...}` (the author, 2026-11-22). A
`loop _,v in t` that uses the value stays.

### A statement takes its argument with no parentheses (#18)

`emit`, as `await`, `throw`, and `return`, is a statement, not a call.

```
;; before
emit(:action [h=but])

;; after
emit :action [h=but]
```

### The idiom of the library is fine (#23)

A datum of the program kept in the control, as IUP does
(`cell=id` at creation, `iup.get(e.h, "CELL")` in the event), is not a
workaround: the C version does the same.

## In an environment

### An event does not carry an encoding of the library (#19, #21)

What the library packs in a string of fixed positions or in a bare
number is decoded by the environment, with the tests of the library
itself: a table of booleans, a tag.

```
;; before
(string.sub(e.status, 5, 5) == "D")     ;; the 6th byte of a string of IUP
(e.but == 1)                            ;; the left button

;; after
e.status.double
(e.button == :left)
```

The events have the names of the other environments, as env-sdl: a key
is `:key.dn [key,code]` and `:key.up` (#25); the mouse is
`:mouse.button.dn [x,y,button]`, `:mouse.button.up`, and
`:mouse.motion [x,y]` (#26). A press and a release are two tags, not a
field `press`, so a loop that only wants presses names its tag.

The same thing has one name everywhere: the buttons are `left`,
`middle`, `right` both in `e.button` and in `e.status`.
