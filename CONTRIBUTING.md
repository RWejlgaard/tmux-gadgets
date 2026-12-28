# Making a gadget

A gadget is a folder in `gadgets/` with a few small bash files. Nothing else has
to know about it: the settings find it by themselves.

```sh
./dev new weather       # start from the template
./dev status weather    # print what it shows on the status bar
./dev menu weather      # try its menu in this terminal
./dev example weather   # make its example for the gallery
./dev check weather     # look for mistakes
```

Then turn it on in the gallery: `prefix + g`, End, Enter, `a`. New gadgets are off
until someone does that.

If the plugin is installed with TPM, work in your own clone and load that one, with
`run-shell ~/path/to/tmux-gadgets/tmux-gadgets.tmux` instead of the `@plugin` line.
For a gadget that's only for yourself you don't need a clone: put its folder in
`~/.config/tmux-gadgets/gadgets/`. A gadget there replaces a built-in one with the
same name.

## gadget.sh

The only file you need:

```bash
NAME="Load"
LABEL="LOAD:"
ABOUT="Load average of the last minute."
SETTINGS=(
    "warn|Yellow from|number|4"
    "crit|Red from|number|8"
)

gadget_status() {
    local load
    load=$(cut -d ' ' -f 1 /proc/loadavg)
    record "$load"
    paint "$(level "${load%.*}")" "$load"
}
```

`gadget_status` prints one line for the status bar, which shows after the label. Print nothing to hide the
gadget, for example when the hardware isn't there. It runs every few seconds, one
gadget after the other, so it has to be quick: put anything slow in a function and call
that with `cached`.

| Variable | |
| --- | --- |
| `NAME` | Name in the settings and menus |
| `LABEL` | Text in front of the status, like `CPU:`. Leave it out for a gadget that speaks for itself, like the clock |
| `ABOUT` | What it shows, in a sentence |
| `CATEGORY` | Where it is in the gallery: `System`, `Hardware`, `Network`, `Tmux`, `Development`, `Media`, `Time`, `Fun` or `Other` |
| `MENU` | What its menu is for, if it has one |
| `MENU_SIZE` | Size of the menu in columns and rows, `76x26` by default |
| `NEEDS` | Tools it can't do without |
| `SETTINGS` | What can be changed, see below |

### Settings

Each one is `"key|label|kind|default"`, and `setting <key>` prints its value. The
kind is one of:

- `number`, a whole number
- `text`
- a list of choices, like `on,off`

Whatever people change is kept in their own `settings.conf`. They get the default
until then, also when a new version changes it.

You don't have to do anything for the label: every gadget has a setting for it, with
`LABEL` as the default. So `gadget_status` shouldn't print it.

### Functions you can use

| Function | |
| --- | --- |
| `setting <key>` | Prints the value of a setting |
| `paint <colour> <text>` | Text in a tmux colour |
| `level <value>` | Prints `green`, `yellow` or `red`, going by settings called `warn` and `crit`. Low values are the bad ones if `crit` is lower than `warn` |
| `record <number>` | Adds to the history for the graph |
| `cached <seconds> <function>` | Prints what the function printed last time, and runs it again in the background when that is longer ago |
| `plain <text>` | Makes text from elsewhere safe to show |

Use `plain` for anything you don't control, like the name of a song or a network.
tmux runs commands in text that looks like `#(command)`.

`$OS` is `Linux` or `Darwin`, and `$GADGET_DIR` is the gadget's own folder.

## menu.sh

Runs when someone clicks the gadget or opens it with the keyboard. Its `gadget.sh`
is loaded already, so you can use the functions and settings from there.

### A graph

If you use `record`, this is a complete menu:

```bash
graph_menu
```

Define `details` before it to print something below the graph; it gets the number
of rows that are left. Set `GRAPH_UNIT` if the values aren't percentages, and
`GRAPH_ZOOM` if they don't go from 0 to 100. See `lib/graph.sh`, and
`gadgets/cpu` and `gadgets/disk` for examples.

### Anything else

```bash
count=0

draw() {
    printf '\n  Pressed %s%d%s times\n' "$BOLD" "$count" "$RESET"
}

on_key() {
    [ "$1" = Space ] && count=$((count + 1))
}

FOOTER="space count   q close"
ui_loop
```

`draw` prints the contents and is called after every key and every `REFRESH`
seconds. `on_key` and `on_click` are optional. `ui_loop` takes care of the rest,
such as closing with `q` and Escape. The names of the keys are in `lib/ui.sh`, and
`gadgets/clock` uses all of it.

### A list

For a list to choose from, `list_menu` takes care of the selection, scrolling and the
mouse:

```bash
items() {
    # <id> <tab> <number of a colour, for a dot> <tab> <text>
    printf 'web\t2\tWeb server\n'
    printf 'db\t1\tDatabase\n'
}

on_choose() {
    act "Restarting $1..." restart_it "$1"
}

list_menu
```

`act` shows the text while the command runs, and the error if it fails. There are also
`confirm`, for before something that can't be undone, and `in_window`, for a command
that needs a window. If `items` uses `cached`, put the name of that function in
`LIST_CHECK`, so that the menu says when it's still checking. See `lib/list.sh`, and
`gadgets/containers` for an example.

`lib/system.sh` has what several gadgets need, such as sizes and dates that work on every
system, the ports that are open, and what runs in each pane. Load it at the top of your
`gadget.sh` with `. "$ROOT/lib/system.sh"`.

For gadgets that are only for fun there is `lib/fun.sh`, which loads that one too. `pick`
chooses something from a list, `value_of cpu` is what another gadget shows, and `show_page`
is a menu that shows what your function `page` prints. See `gadgets/excuse` for an example.

### open.sh

With an `open.sh` instead of a `menu.sh` nothing is opened for you. Use it for a
menu made by tmux itself, with `show_menu`, like `gadgets/wlan` does.

## example.txt

What the gallery shows, for people who don't have the gadget yet. The first line is what
`gadget_status` prints, then comes an empty line, and then what's in the menu. It's plain
text with the [styles of tmux](https://man.openbsd.org/tmux.1#STYLES):

```
#[fg=yellow]3 WAITING#[fg=default]

  #[bold]Sessions
```

`./dev example weather` makes one from what the gadget shows on your computer right now.
Everyone can see it, so replace anything private, like the names of your networks and
servers. Pick a moment when the gadget has something interesting to show, or make that up.

With an `open.sh`, the first line of the menu is its title, and `---` is a separator.

## Before you open a pull request

- `./dev check` passes, also with [ShellCheck](https://www.shellcheck.net/)
  installed. CI runs the same.
- It works with bash 3.2 if it's for macOS too: no `mapfile`, no associative arrays,
  no `${x,,}`.
- It prints nothing on systems it doesn't support.
- It's in the table in the README.
- `gadgets/default.conf` is only for what nearly everyone wants to see. Leave new
  gadgets out of it.

### The title

Pull requests are squashed into one commit with the title of the pull request, and
that decides the next version. So it has to be a
[conventional commit](https://www.conventionalcommits.org/):

| Title | For | Version |
| --- | --- | --- |
| `major: ...` | Something that breaks for users, like a setting that's gone | 1.2.3 → 2.0.0 |
| `feat: ...` | Something new, like a gadget | 1.2.3 → 1.3.0 |
| `fix: ...`, `perf: ...`, `revert: ...` | Something that works better | 1.2.3 → 1.2.4 |
| `docs: ...`, `refactor: ...`, `test: ...`, `ci: ...`, `build: ...`, `style: ...`, `chore: ...` | Everything else | No release |

You can add a scope, like `fix(battery): ...`. `feat!: ...` or a line in the
description that starts with `BREAKING CHANGE: ` also makes it a major version.

The release is made as soon as the pull request is merged.
