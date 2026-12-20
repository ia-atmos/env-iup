# API

The environment is the directory of this repository, given to the
compiler with `--env` (`atmos --env=<dir>/ prog.atm`). Its file
`env.atm` declares the table `iup`
and runs the program inside the loop of [IUP][iup]. The binding is thin
and generic: it has a few functions over the generic interface of IUP
(`IupCreate`, `IupSetStrAttribute`, `IupGetAttribute`,
`IupSetCallback`), and not one function per control. The classes, the
attributes, and the callbacks are those of the documentation of IUP.

- [Functions](#functions)
- [Events](#events)
- [What a callback returns](#what-a-callback-returns)
- [Handles](#handles)
- [Time and termination](#time-and-termination)
- [Tests in the program](#tests-in-the-program)
- [Test mode](#test-mode)

## Functions

### `iup.new(class, t)`

Creates a control of a class of IUP, given by its name: `:label`,
`:button`, `:text`, `:list`, `:val`, `:progressbar`, `:canvas`,
`:hbox`, `:vbox`, `:gridbox`, `:scrollbox`, `:fill`, `:dialog`,
`:menu`, `:item`, and any other. Evaluates to its [handle](#handles).

The optional table `t` has the attributes and the children of the
control:

- A named field is an attribute, as in [`iup.set`](#iupseth-name-v).
- A positional field is a child, in order. A child is a handle with no
  parent.

```
pin txt = iup.new(:text,   [value=0, readonly=true, size=60])
pin but = iup.new(:button, &[title="Count"])
pin dlg = iup.new(:dialog, [title="Counter", iup.new(:hbox, [txt, but, ngap=10])])
```

Errors: `invalid class`, `invalid attributes`, `invalid child`,
`invalid value`.

### `iup.set(h, name, v)`

Sets an attribute of a control. The name is that of IUP, as a tag, in
any case (`:title` is `TITLE`), as the keys of `iup.new`; a text is also
accepted (`"title"`). The value is:

- text (bytes or a tag), as it is;
- a number, converted to text;
- a boolean: `"YES"` or `"NO"`;
- `nil`: the attribute gets its default back.

The name `HANDLENAME` gives the control a global name
(`IupSetHandle`), which the [test mode](#test-mode) uses.

A name that IUP does not know is an attribute of the program, which
`iup.get` reads back. As any attribute of IUP, a control that does not
have it takes it from its parent.

### `iup.get(h, name)`

Reads an attribute of a control: new bytes, or `nil`. The `:value` of
a list of one choice (not `multiple`, no `editbox`) is the index of the
selected item, from 1, as a number, or `nil` for none (the author,
2026-12-20), and `iup.set(lst, :value, n)` selects the item `n`. A number comes
as text: use `to.number`. Text is compared by its content with `??`:
`iup.get(txt, :value) ?? ("2")`.

### `iup.show(h)`, `iup.hide(h)`

Shows or hides a dialog.

### `iup.popup(h, x, y)`

Shows a menu or a dialog as a popup of IUP, which holds the other
dialogs until it closes. The position is optional: a menu opens at the
mouse, and a dialog at the center of its parent.

A popup of IUP only returns when it is closed, so it is not shown at
once: it is shown when the program ends its reaction, and the event
`:popup [h]` tells that it was closed.

```
iup.popup(menu)
val e = await <@item :action || @menu :popup>
if e ?? :action {
    ;; the item was chosen
}
```

### `iup.update(h)`

Asks a control to be drawn again. A canvas then receives `:action`.

### `iup.draw(h, op, ...)`

Draws on a canvas, with the operations of `IupDraw`. The color and the
style are attributes of the canvas (`DRAWCOLOR`, `DRAWSTYLE`,
`DRAWLINEWIDTH`, `DRAWFONT`).

| Operation | |
|-----------|-|
| `iup.draw(h, :begin)` | Starts to draw |
| `iup.draw(h, :end)` | Shows what was drawn |
| `iup.draw(h, :line, x1, y1, x2, y2)` | A line |
| `iup.draw(h, :rectangle, x1, y1, x2, y2)` | A rectangle |
| `iup.draw(h, :arc, x1, y1, x2, y2 [, a1, a2])` | An arc of the ellipse inside a rectangle, between two angles in degrees (the whole of it, by default) |
| `iup.draw(h, :text, str, x, y)` | A text |

A canvas is drawn in the reaction to its `:action`:

```
loop on @cnv :action {
    iup.draw(cnv, :begin)
    iup.set(cnv, :drawcolor, "255 0 0")
    iup.set(cnv, :drawstyle, "FILL")
    iup.draw(cnv, :arc, 10, 10, 50, 50)
    iup.draw(cnv, :end)
}
```

## Events

A callback of a control is an event: a table with the tag of the
callback and the handle of the control in the field `h`. The callbacks
are set in every control that `iup.new` creates. The event goes to its
control, as a place, and only there (`atm_emit_to`): it is awaited at
the handle, `await @but :action`, and not by a pattern on `h`. A
control that is never awaited needs no handle in the program; one that
is must have one. To react to many controls, a task per control in a
pool awaits at its own (the cells of `exs/7guis/cells.atm`).

| Event | Callback of IUP | |
|-------|-----------------|-|
| `:action [h]` | `ACTION` | A button was pressed, an item of a menu was chosen, a canvas must be drawn |
| `:action [h,text,item,state]` | `ACTION` of a list | An item (from 1, its `text` as bytes) was selected (`state` is `true`) or unselected |
| `:key.dn [h,char,key,raw]` | `K_ANY` | A key was pressed in a control, as in every graphical environment (atmos-envs#23): `char` is the byte of a printable ASCII key, in lowercase (`'a'`, `'1'`, `'+'`, `' '`), and `'\n'`, `'\t'` for Enter and Tab; `key` is the tag of a key with no char (`:Escape`, `:Backspace`, `:Delete`, `:Insert`, `:Home`, `:End`, `:Menu`, `:PrintScreen`, `:Pause`, `:Page.Up`, `:Arrow.Left`, `:Lock.Caps`, `:Function.1`, `:Ctrl.Left`, `:Shift.Right`, `:Alt.Left`), and of Enter, Space and Tab, which have both; for any other key with a char, `key` is the char itself (`'a'` gives `char='a'` and `key='a'`). `keypad` would be true for a key of the keypad, but IUP does not tell it apart: its keys come as the main ones, and `keypad` is always nil. `raw` is the code of the key in IUP (`K_*` of `iupkey.h`, the keysym of X), with no bits of Shift, Ctrl, Alt: always set, and not portable. A key that is not ASCII has only `raw`; Meta has no code in IUP |
| `:key.up [h,char,key,raw]` | `KEYPRESS_CB` | A key was released; IUP only tells it for a canvas |
| `:value [h]` | `VALUECHANGED_CB` | The user changed a text, a list, a slider; a list of one choice also gives `value`, the index of its item, as `iup.get` |
| `:close [h]` | `CLOSE_CB` | The user closed a dialog |
| `:mouse.button.dn [h,x,y,button,status]` | `BUTTON_CB` | A button of the mouse (`button` is `:left`, `:middle`, or `:right`) was pressed on a canvas |
| `:mouse.button.up [h,x,y,button,status]` | `BUTTON_CB` | The same, released |
| `:mouse.motion [h,x,y,status]` | `MOTION_CB` | The mouse moved on a canvas |
| `:focus [h,focus]` | `GETFOCUS_CB`, `KILLFOCUS_CB` | A control got or lost the focus of the keyboard |
| `:popup [h]` | | A popup was closed |

```
await @but :action           ;; this button
loop e on @cnv :mouse.button.dn {   ;; the mouse on this canvas
    print(e.x, e.y)
}
loop e on @txt :focus {         ;; this field
    print(e.focus)
}
```

The `status` of an event of the mouse is a table of booleans, and not
the string of fixed positions of IUP: `shift`, `ctrl`, `alt`, and `sys`
for the keys that are down, `left`, `middle`, and `right` for the
buttons that are down, and `double` for a double click:

```
loop e on @cnv :mouse.button.dn {
    if e.status.double {
        ;; a double click
    }
}
```

An event is emitted inside its callback, so the program reacts before
IUP goes on. The exception is an event that happens while the program
reacts, because it called a function of IUP that called a callback:
it waits for the reaction to end.

## What a callback returns

Some callbacks return a value to IUP: a `CLOSE_CB` that returns
`IUP_IGNORE` keeps its dialog open. An event returns nothing, so the
program sets what a callback will return before it happens, in an
attribute of the control with the name of the callback and the prefix
`ATM_`:

```
iup.set(dlg, :atm_close_cb, "IGNORE")      ;; the dialog does not close
await @dlg :close                        ;; the user tried
```

The values are `DEFAULT` (when not set), `IGNORE`, `CONTINUE`, and
`CLOSE`.

## Handles

A handle is a native value of the language, which holds a control:

- A handle is declared with `pin`, as any value that is created. A
  control with no parent is destroyed when its handle is released, at
  the end of the block of its `pin`.
- A control inside another belongs to it: a dialog destroys all its
  controls. Their handles become invalid, and any function raises
  `invalid handle` for them.
- A control outlives its handle while it has a parent: an event gets
  a new handle for it.

An event holds the handle of its control, so it cannot leave the block
of that handle.

## Time and termination

`env.atm` ends with the table of the environment, which the runtime
drives (the protocol of the manual of Atmos, "Environments"). As the
primary environment (the first `--env`), its `sleep(dt)` waits in the
loop of IUP (`IupLoopStepWait`) up to the next timer of the program, or
until input, or until its `wake` (`IupPostMessage`, from any thread);
the runtime then emits the time that elapsed, so `await 1s` and
`loop dt on :clock` work as usual. A callback of IUP emits its event at
once. While a popup is open, it runs a loop of its own inside `sleep`,
and a timer of the environment emits the time. As a secondary
environment, only its `step.pre` runs, which processes what IUP has
ready, with no wait, and the time comes from the primary.

Another environment may follow it in the same program, such as
[`ia-atmos/env-uv`][uv] for the network (`exs/iup-net.atm`, with
`--env=./ --env=../env-uv/`): its step runs after each sleep of IUP.

The program terminates when its main chunk terminates, and not when
the last dialog is closed: a program normally ends with a
`watching @dlg :close { ... }`.

## Tests in the program

Under `--test` (`atmos --env=./ --test prog.atm`), the `test` blocks of the program
run, and `env.atm` knows it by a `test` block of its own, which sets a
flag of its C. Then a dialog is created and not shown (`iup.show` maps
it, so its controls exist and their attributes work), a popup is not
shown, and the runtime runs no loop of the environment: the time and the
events come from the test, as the time (`emit @:global (100ms)`) or the
end of a popup (`emit @menu :popup`). The test drives the program
by emitting the events of IUP itself, with no script. What a test cannot
emit is in `iup.test`: `iup.test.shot(path)` saves the screen.
`iup.testing()` tells whether the program runs under `--test`.

```
test {
    spawn Counter()
    emit @but :action
    print(iup.get(txt, :value))
    emit @:global (100ms)       ;; the time, from the test
}
```

IUP still needs a display (`xvfb-run`). See `tst/unit.atm`.

## Test mode

With the variable `IUP_ATM_SCRIPT`, the program runs with no person,
under a script of actions at given times, and with a virtual time that
passes in steps of 10ms. It needs a display, such as `xvfb-run`.

The script is a list of actions `ms:action:...`, separated by `;`. A
control is given by its `HANDLENAME`.

| Action | |
|--------|-|
| `ms:click:name[:x,y]` | Presses and releases the left button of the mouse on a control, at its center or at a position inside it |
| `ms:dclick:name[:x,y]` | A double click of the left button |
| `ms:rclick:name[:x,y]` | The same with the right button |
| `ms:move:name[:x,y]` | Moves the mouse |
| `ms:set:name:ATTR=value` | Sets an attribute as if the user did it: the `VALUECHANGED_CB` is called |
| `ms:get:name:ATTR` | Prints an attribute, as `name.ATTR = value` |
| `ms:key:name:c` | Gives the focus to a control (if it has not), and presses and releases a key (through XTest): a character, or a code such as `0xFF1B` |
| `ms:act:name` | Chooses an item of a menu: its `ACTION` is called, and the menu is closed |
| `ms:close:name` | Closes a dialog: the `CLOSE_CB` is called |
| `ms:shot:file.png` | Saves the screen (needs `import`, of ImageMagick) |
| `ms:quit` | Terminates the program |

```
IUP_ATM_SCRIPT="100:click:but;200:get:txt:VALUE;300:close:dlg" \
    xvfb-run -a ../lang/atmos --env=./ exs/button-counter.atm
```

The clicks and the moves are real events of X, through the extension
XTest of the server (`Xvfb` has it), when `libXtst` is installed: GTK
takes them as those of a person, and an item of a menu can be clicked.
Without it they are the events that IUP synthesizes, which a menu of GTK
ignores (then `act` chooses an item). The other actions call the
callbacks of IUP directly.

[iup]: https://www.tecgraf.puc-rio.br/iup/
[uv]: https://github.com/ia-atmos/env-uv
