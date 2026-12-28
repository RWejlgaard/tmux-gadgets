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
| `worldclock` | The time in another time zone | Hours of the day compared between time zones |
| `fuzzy` | The time, as precisely as a friend would tell you | The exact time and a calendar |
| `updates` | Packages with an update, and if a reboot is needed | The packages, and install them |
| `containers` | Running containers | Start, stop, logs, shell |
| `vms` | Running virtual machines | Start, stop, pause, console |
| `brightness` | Brightness of the screen | Change it, also of the keyboard, and the night light |
| `mounts` | USB sticks and other removable drives | Mount, open, unmount, eject |
| `ping` | Time to reach a host | History graph, lost packets, your router |
| `hosts` | Whether your servers are up | Each host, connect with SSH |
| `ports` | Ports your own programs listen on | Everything that is listening, open in browser, stop |
| `git` | Branch and changes of the repository you're in | Changed files, diff, log, fetch |
| `claude` | Claude Code sessions that wait for you, or are busy | Go to a session |
| `net` | Download and upload per second | History graph, total per network device |
| `fleet` | Load, memory and disk of your servers | The numbers of each one, connect with SSH |
| `sites` | Whether your websites answer | Status and time of each one, open in browser |
| `expiry` | What expires first: certificates, domains, your own dates | All of them with the days left |
| `listening` | A port that wasn't open before | Approve it, or stop the program |
| `wireguard` | Which VPN is up, and if the other end answers | Turn tunnels on and off |
| `dns` | Time to look up a name | History graph, compared with public servers |
| `sync` | What Syncthing still has to sync, and conflicts | The conflicts, and go there |
| `services` | Services that failed | Log, start again, clear |
| `cron` | Scheduled jobs of systemd that failed | When each one ran, log, run now |
| `processes` | A program that keeps a core busy for minutes | All of them, and stop one |
| `reboot` | A newer kernel, or programs that use old libraries | Which programs |
| `pressure` | How long programs wait for the CPU, memory or disk | History graph, each kind |
| `swap` | Swap in use | History graph, which programs it's from |
| `disk-io` | Reads and writes per second | History graph, busiest programs |
| `backup` | Days since the last backup | When it was |
| `gpu` | Use and memory of the graphics card | History graph, temperature |
| `fans` | Speed of the fastest fan | History graph, all fans |
| `snitch` | Which program uses the microphone or camera | All of them, mute the microphone |
| `disk-health` | A drive that is failing | What each drive says |
| `peripherals` | A mouse or headphones with an empty battery | The charge of each device |
| `ups` | Minutes left when the power is out | What the UPS says |
| `jobs` | Long commands in other panes, running or finished | How long they took, go there |
| `agents` | Coding agents that wait for you or are busy | Go to one |
| `ssh` | Panes with a connection to another computer | Where to, go there |
| `forgotten` | Windows where nothing happened for days | Go there, or close them |
| `bell` | Windows that rang the bell | Go there, choose which to watch |
| `launcher` | A button | A menu of your own commands |
| `github` | Reviews that wait for you, failed checks of yours | Open them in the browser |
| `unpushed` | Repositories with commits only you have | Which ones, go there |
| `tests` | Last test result of the project you're in | The tests that failed |
| `log-watch` | New errors in a log file | History graph, last lines |
| `kube` | Cluster and namespace of kubectl | Switch to another |
| `profile` | Account of AWS, Google Cloud and Azure | Switch to another |
| `media` | The song that's playing | Pause, skip, go back |
| `volume` | Volume | Change it, mute, choose the output |
| `timer` | A countdown, for pomodoro | Start, pause, stop |
| `agenda` | Your next appointment | Today and tomorrow |
| `tasks` | Open tasks in a text file | Tick off, add |
| `inbox` | Unread mail | Who it's from and the subject |
| `command` | The output of a command of your own | All of its output |
| `moon` | The phase of the moon | What it looks like, sunrise and sunset |
| `year` | How much of the year is gone | The months and the days that are left |
| `beats` | Internet Time, in beats | The beats in hours |
| `season` | Which of the 72 Japanese seasons it is | This one and the next |
| `countdown` | Days until something you're waiting for | All of your dates |
| `world` | The time for colleagues, coloured by whether they're awake | What each one is probably doing |
| `late` | That it's past your bedtime | How much sleep you can still get |
| `streak` | How long ago you took a break | Your day so far |
| `commute` | Your next train or bus | The departures of today |
| `meeting-cost` | How long a call takes, and if that's too long | What it costs |
| `bins` | Which bin has to go out | When each one is collected |
| `rain` | That it's about to rain | The next hours |
| `sticky` | One line that you wrote to yourself | Write it, take it off |
| `where-was-i` | What you were doing before you went away | The last times, go there |
| `clip` | What you're about to paste | Everything you've copied, paste it |
| `copy-mode` | That you've scrolled back | Go to the end |
| `zoomed` | Panes hidden behind the zoomed one | Which ones, go there |
| `wrong-pane` | That you're typing in several panes at once | Which ones, turn it off |
| `nested` | That there's a tmux inside a tmux | Which of them gets your keys |
| `sessions-saved` | How long ago you saved your sessions | Save them, bring them back |
| `elevator` | Your windows as floors | Choose a floor |
| `full-in` | In how many days your disk is full | How fast it's going |
| `tmpfiles` | Room taken by old downloads, caches and build folders | The largest, put them in the trash |
| `oom` | Which program was stopped because the memory was full | What and when |
| `keep-awake` | That your computer won't go to sleep | Turn it on for some hours, or until a command is done |
| `sudo` | That sudo works without your password | In which panes, lock it |
| `who-else` | Someone else on this computer | Who, and from where |
| `watts` | What the electricity of the processor cost today | The days before |
| `layout` | The layout of your keyboard | Switch to another one |
| `data-cap` | Data used on a network with a limit | What's left, and how much that is a day |

These aren't very useful:

| Gadget | Shows | Menu |
| --- | --- | --- |
| `achievements` | Trophies for things you did anyway | The cabinet |
| `apology` | That your computer is sorry it crashed | What happened, forgive it |
| `bingo` | How close you are to a bad day | Today's card |
| `blink` | A face that stares at you | Stare back |
| `cat` | A cat that sleeps on the warmest gadget | Stroke it |
| `coin` | Heads or tails | Flip it |
| `days-since` | Days since a mistake of your choice | The sign, start over |
| `dungeon` | Your health and floor | A dungeon where your largest programs are the monsters |
| `excuse` | A new excuse every hour | Copy it |
| `fire` | A fire that burns hotter when the processor is busy | Sit by it |
| `fish` | A fish for each session | Watch them, switch to a session |
| `fortune-cookie` | A cookie a day | Crack it |
| `garden` | A plant for each repository | Which ones you neglect |
| `ghost` | A pane that you closed, after midnight | Who has passed away |
| `heat-death` | The time until the end of the universe | How far along it is |
| `hold-music` | Hold music while a command takes long | Your place in the queue |
| `horoscope` | What the stars say about your computer | The whole reading |
| `iss` | When the space station flies over you | The next times, where it is now |
| `landlord` | The rent for your panes | The bill |
| `loading` | 99% | What it's doing |
| `magic8` | An answer | Ask it something |
| `nothing` | That it's on | |
| `odometer` | How far your terminals have scrolled | In football pitches |
| `on-this-day` | A commit of yours from this day in an earlier year | All of them |
| `pet` | How your computer feels | Feed it |
| `plant` | A plant that grows while you commit every day | The last weeks |
| `plaque` | The program that has run the longest | The runners-up |
| `radio` | What's on air | The news, read from your status bar |
| `reviews` | What a program thinks of your computer | What the others say |
| `rival` | Who has the best uptime, you or another computer | The score |
| `rock` | A rock | Spend time with it |
| `sheep` | The number of sleeping processes | Count along |
| `slots` | A slot machine | Spin it |
| `snow` | Snow, in winter | Look outside |
| `stonks` | CPU and memory as shares | The market |
| `terms` | The terms of today | Accept them, or don't |
| `threat-level` | How many root shells are open | Where they are |
| `tide` | Your disk as the sea | The beach |
| `tidiness` | Lines you've added or deleted today | For each repository |
| `top-command` | The command you typed the most today | The top ten |
| `train` | A train, when a long command is done | The last arrivals |
| `tree-rings` | Uptime, with a ring for every month | The whole tree |
| `tycoon` | Money made with what your processor doesn't use | Spend it |
| `weather-inside` | The weather in your computer | The forecast |

At first only `cpu`, `mem` and `clock` are on. The [gallery](#adding-gadgets) shows what
the others look like, and turns them on.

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
end. It opens a window with the gadgets on your status bar, where you can add and remove
them, change their order, and change the settings of each one. The status bar follows along.

| Key | Action |
| --- | --- |
| `a`, or click *Add gadgets* | Open the gallery |
| ↑ ↓ | Select a gadget |
| Space, Enter, or click the box | Turn it off for now, and on again |
| `x`, Delete | Remove it |
| Shift + ↑ ↓, or `K` `J` | Move it |
| → or Tab | Go to its settings; ← or Tab goes back |
| Enter, or click a setting | Change it |
| `r` | Back to the default: the setting, or in the list which gadgets there are and their order |
| `q`, Esc | Close |

The result is saved in `~/.config/tmux-gadgets/`, in files you can also edit
yourself:

- `gadgets.conf` has a gadget per line from left to right, with a `#` in front of
  the disabled ones.
- `settings.conf` has the settings that aren't the default, like `cpu.warn=60` or
  `wlan.label=Wi-Fi`.

Every gadget has a label, the text in front of it. Change `CPU:` to `Processor`, to
an icon, or to nothing at all.

### Adding gadgets

Press `a` in the settings for a gallery of all gadgets. It shows an example of each one
on the status bar, in your own colours, and of what opens when you click it. The examples
are made up, so you can also see gadgets that your computer has nothing to show for.

| Key | Action |
| --- | --- |
| Any letter | Search by name and description |
| ← → | Choose a category |
| ↑ ↓ | Select a gadget |
| Enter, or click the box | Add it, or remove it |
| Shift + ↑ ↓ | Scroll the example if it doesn't fit |
| Esc | Clear the search, or go back |

A new gadget goes after the one you had selected in the settings, or in the folder if you
had selected that or something in it. The next one you add goes after that. A gadget keeps
its settings when you remove it.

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
- **Updates**: works with Portage, pacman, apt, dnf, zypper, apk, xbps, Homebrew,
  Flatpak and the updates of macOS. On Arch, install `pacman-contrib`; without it, it
  only knows what your last `pacman -Sy` found. Checking never needs root, and installing
  asks for your password in a window of its own.
- **Containers**: `podman`, `docker` or `nerdctl`.
- **Virtual machines**: `virsh` (libvirt), VirtualBox, or on macOS UTM or Parallels.
- **Brightness**: nothing for a laptop with Linux and systemd or elogind, otherwise
  `brightnessctl`. For separate screens `ddcutil`, and on macOS `brightness` from
  Homebrew. The night light is that of KDE or GNOME, or `nightlight` on macOS.
- **Drives**: `lsblk` and `udisksctl` (udisks2) on Linux, nothing on macOS.
- **Ping**: sends three packets to 1.1.1.1 every 10 seconds, unless you change that in
  the settings.
- **Hosts**: shows nothing until you fill in your hosts in the settings, like
  `web-1 admin@web-2 example.com:443`. The last one tries a port instead of ping.
- **Ports**: `ss` on Linux, or `lsof`.
- **Claude Code**: a version that has `claude agents --json`.
- **To fill in first**: `fleet`, `sites`, `expiry`, `log-watch`, `command`, `bins`, `rain`,
  `iss`, `commute`, `countdown`, `data-cap` and `rival` show nothing until you've set them
  up in their settings. `fleet` needs SSH keys that work without a
  password. `log-watch` counts from the moment you turn it on.
- **Services and scheduled jobs**: systemd. `services` also works with OpenRC and launchd.
- **Only on Linux**: `reboot`, `pressure`, `fans`, `snitch` and `meeting-cost` (with
  `pactl`), `cron`, `watts` and `oom`. `oom` and `apology` read the system log, which some
  distributions only allow for the group `systemd-journal` or `adm`.
- **What goes over the internet**: `rain` sends the place you filled in to open-meteo.com
  every 10 minutes. `iss` downloads the orbit of the space station from celestrak.org, and
  works out the rest here.
- **Your history**: `top-command` reads the history of your shell for today, and shows
  nothing but the names of commands. In bash and zsh that needs times in the history, with
  `HISTTIMEFORMAT` and `setopt extended_history`.
- **Keep awake**: systemd or elogind on Linux, nothing on macOS. It stops when tmux does.
- **Keyboard layout**: KDE, GNOME, Sway, Hyprland, macOS or `setxkbmap`. It can only switch
  in KDE and Sway.
- **Clutter**: `trash-put`, `trash` or `gio`, to put things in the trash. Without one of
  those it only shows them.
- **Media**: `playerctl` on Linux. On macOS it knows Spotify and Music, and other players
  with `nowplaying-cli`.
- **Volume**: `wpctl`, `pactl` or `amixer`, nothing on macOS. `switchaudio-osx` to choose
  the output there.
- **GPU**: `nvidia-smi` for NVIDIA, nothing for AMD and macOS.
- **Disk health**: udisks2, which asks the drives without needing root. Also software
  RAID, ZFS, and nothing on macOS.
- **Device batteries**: UPower. **UPS**: NUT or apcupsd. Nothing on macOS for both.
- **GitHub**: `gh`, signed in with `gh auth login`.
- **Agenda**: `khal`, `gcalcli`, or `icalBuddy` on macOS.
- **Inbox**: `notmuch`, `mu`, or mail in Maildir folders.
- **Backup**: Time Machine, or `restic` and `borg` if tmux has their variables, like
  `RESTIC_REPOSITORY`. For anything else choose a file that every backup changes.
- **Expiry dates**: `openssl` and `whois`. **DNS**: `dig` or `drill`, or `getent`, which
  can only ask your own server. **Syncthing**: `curl`.
- **VPN**: NetworkManager or `ip` on Linux, nothing on macOS.
- **Coding agents**: goes by the words on their screen, so a new version of an agent can
  confuse it. For Claude Code alone, `claude` is more precise.
- **Tailscale**: the `tailscale` command. On Linux, only root can change the exit node
  or turn Tailscale on and off, unless you make your user its operator. Do this once:

  ```sh
  sudo tailscale set --operator=$USER
  ```

  Without it the gadget still shows the status, but the menu asks for your password
  for every change. You can also press `a` when it asks, which does the same.

## What your shell can tell

Two gadgets know more with a hook in your shell: `jobs` whether a command failed, and
`profile` which `AWS_PROFILE` you've set since the shell started. Without it, `jobs` only
says that a command has finished. The one for `sudo` is [below](#sudo).

```sh
# ~/.bashrc
gadgets_tell() {
    tmux set -p -t "$TMUX_PANE" @gadgets-exit "$?" \; set -p -t "$TMUX_PANE" @gadgets-aws "$AWS_PROFILE"
}
[ -n "$TMUX" ] && PROMPT_COMMAND="gadgets_tell${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ~/.zshrc, with the same function
[ -n "$TMUX" ] && precmd_functions=(gadgets_tell $precmd_functions)
```

```fish
# ~/.config/fish/config.fish
if set -q TMUX
    function gadgets_tell --on-event fish_postexec
        tmux set -p -t $TMUX_PANE @gadgets-exit $status \; set -p -t $TMUX_PANE @gadgets-aws "$AWS_PROFILE"
    end
end
```

### Sudo

The `sudo` gadget can't ask sudo whether it still knows your password, because that puts a
line in the system log every time. So your shell has to tell when you used it. The gadget
then counts from there, for the minutes in its settings.

```sh
# ~/.bashrc or ~/.zshrc
sudo() {
    command sudo "$@" || return
    [ -z "$TMUX" ] || tmux set -p -t "$TMUX_PANE" @gadgets-sudo "$(date +%s)"
}
```

```fish
# ~/.config/fish/functions/sudo.fish
function sudo --wraps sudo
    command sudo $argv; or return
    set -q TMUX; and tmux set -p -t $TMUX_PANE @gadgets-sudo (date +%s)
end
```

## Launcher

The `launcher` gadget shows what is in `~/.config/tmux-gadgets/launcher.conf`, a command
per line. It runs in a `popup`, a `window` or in the `background`, which tells you when
it's done.

```
Disk usage | popup | df -h
System log | window | journalctl -f
Build      | background | make -C ~/src/shop
```

## History

The graphs go back up to 7 days. Samples are taken when the status bar updates,
so there are gaps for the time that no tmux client was attached. They are kept in
`~/.local/state/tmux-gadgets/samples/`, in a file per gadget that takes up to 3 MB.
