# tmux-gadgets

Status bar gadgets for tmux that open a menu when you click them, or select
them with the keyboard.

```
WLAN: ON | BT: ON | BAT: 81% - 5h 5m | CPU: 4% | RAM: 21% | TEMP: 41°C | DSK: 6% | 10:58:49
```

| Gadget | Shows | Menu |
| --- | --- | --- |
| `emerge` | Progress of a running `emerge` (Gentoo) | Time left and recently finished packages |
| `wlan` | Wi-Fi on or off | Network selector |
| `tailscale` | Tailscale on or off, or the exit node | Exit nodes, SSH to machines, on and off |
| `bluetooth` | Bluetooth on or off | Connect, disconnect and pair devices |
| `battery` | Charge and time left | History graph, power draw, health, power profile |
| `cpu` | CPU use | History graph, load, top processes |
| `mem` | Memory use | History graph, largest programs |
| `temp` | CPU temperature | History graph, all sensors |
| `disk` | Space used on `/` | History graph, free space per filesystem |
| `clock` | The time | Calendar with ISO week numbers |

At first only `cpu`, `mem` and `clock` are on. Turn on the others in the
[settings](#settings).

A gadget hides itself when it has nothing to show, like the battery on a
desktop.

Missing one? [A gadget is a small folder](CONTRIBUTING.md), and you can keep your
own in `~/.config/tmux-gadgets/gadgets/`.

## Install

Needs tmux 3.4 or newer, and bash. Closing a menu by clicking outside it needs
tmux 3.8; older versions close it with `q`.

With [TPM](https://github.com/tmux-plugins/tpm), add the plugin to
`~/.tmux.conf`, and put `#{gadgets}` where you want the gadgets:

```tmux
set -g @plugin 'RWejlgaard/tmux-gadgets'

set -g mouse on
set -g status-interval 5
set -g status-right '#{gadgets} '
```

Then press `prefix + I` to install it, and `prefix + U` to update it.

That follows the latest changes. To stay on one of the
[releases](https://github.com/RWejlgaard/tmux-gadgets/releases), add its version:

```tmux
set -g @plugin 'RWejlgaard/tmux-gadgets#v1.0.0'
```

Without TPM, clone the repository and add this below the `status-right` line:

```tmux
run-shell ~/path/to/tmux-gadgets/tmux-gadgets.tmux
```

`#{gadgets}` also works in `status-left`. If `status-right-length` or
`status-left-length` still has its default value, the plugin raises it to 200 so
that the gadgets fit.

## Use

Click a gadget to open its menu. Click it again, or anywhere else, to close it.

Without a mouse, press `prefix + g`:

| Key | Action |
| --- | --- |
| ← → | Select a gadget |
| Home, End | Select the first or last one |
| Enter | Open its menu |
| Any other key | Cancel |

This replaces what tmux 3.8 has on `prefix + g` by default, which is moving
floating panes. Set `@gadgets-key` to use another key.

### Settings

While you're selecting with `prefix + g`, a `SETTINGS` gadget shows up at the
end. It opens a window with all gadgets, where you can turn them on and off, change
their order, and change the settings of each one. The status bar follows along.

| Key | Action |
| --- | --- |
| ↑ ↓ | Select a gadget |
| Space, Enter, or click the box | Turn it on or off |
| Shift + ↑ ↓, or `K` `J` | Move it |
| → or Tab | Go to its settings; ← or Tab goes back |
| Enter, or click a setting | Change it |
| `r` | Back to the default: the setting, or in the list which gadgets are on and their order |
| `q`, Esc | Close |

The result is saved in `~/.config/tmux-gadgets/`, in files you can also edit
yourself:

- `gadgets.conf` has a gadget per line from left to right, with a `#` in front of
  the disabled ones.
- `settings.conf` has the settings that aren't the default, like `cpu.warn=60` or
  `wlan.label=Wi-Fi`.

Every gadget has a label, the text in front of it. Change `CPU:` to `Processor`, to
an icon, or to nothing at all.

### Folders

Gadgets can be grouped in folders. A folder takes up little room on the status bar,
and clicking it lists the gadgets inside with what they show. Choose one to open its
menu.

In the settings, `n` puts the selected gadget in a new folder and asks for a name.
Leave the name empty for a folder that only shows as `[…]`. Move other gadgets in and
out with `J` and `K`, rename the folder in its settings, and remove it with `x`, which
keeps the gadgets.

In `~/.config/tmux-gadgets/gadgets.conf` that looks like this:

```
[System]
  cpu
  mem
[/]
[]
  wlan
  bluetooth
[/]
clock
```

A folder hides itself while nothing in it has something to show. Folders can't be
inside other folders.

## Options

| Option | Default | |
| --- | --- | --- |
| `@gadgets-key` | `g` | Key after the prefix that starts selecting |
| `@gadgets-mouse` | `on` | Set to `off` to leave the mouse bindings of the status bar alone |

To open a menu with a key of its own, for example Bluetooth with `prefix + b`:

```tmux
bind b run-shell -b '~/.tmux/plugins/tmux-gadgets/scripts/gadget-menu.sh bluetooth "#{client_name}"'
```

## What the gadgets need

Everything is optional; without it, a gadget or part of its menu is missing.

- **Linux**: `rfkill` (Wi-Fi and Bluetooth state), NetworkManager (network
  selector), BlueZ's `bluetoothctl`, `sensors` from lm-sensors (the list of
  sensors), `powerprofilesctl` (power profile), `genlop` (time left for emerge).
  The emerge gadget reads `/var/log/emerge.log`, so you have to be in the
  `portage` group.
- **macOS**: `blueutil` for the Bluetooth menu and `osx-cpu-temp` for the
  temperature. The Wi-Fi menu only turns it on or off and opens the settings.
- **Tailscale**: the `tailscale` command. On Linux, only root can change the exit node
  or turn Tailscale on and off, unless you make your user its operator. Do this once:

  ```sh
  sudo tailscale set --operator=$USER
  ```

  Without it the gadget still shows the status, but the menu asks for your password
  for every change. You can also press `a` when it asks, which does the same.

## History

The graphs go back up to 7 days. Samples are taken when the status bar updates,
so there are gaps for the time that no tmux client was attached. They are kept in
`~/.local/state/tmux-gadgets/samples/`, in a file per gadget that takes up to 3 MB.
