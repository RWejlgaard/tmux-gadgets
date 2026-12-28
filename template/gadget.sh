# What the settings show about the gadget
NAME="@NAME@"
# In front of what gadget_status prints. People can change it in the settings.
LABEL="@NAME@:"
# System, Hardware, Network, Tmux, Development, Media, Time, Fun or Other
CATEGORY="Other"
ABOUT="Says hello."
MENU="Who's logged in"
# Tools it can't do without, if any
NEEDS=""

# Size of the menu in columns and rows, with its border
MENU_SIZE=50x14

# What can be changed in the settings, as "key|label|kind|default". The kind is
# number, text, or a list of choices like on,off. Read one with: setting <key>
SETTINGS=(
    "greeting|Greeting|text|Hello"
)

# Prints the text for the status bar after the label, on one line. Print nothing to hide the gadget.
# This runs every few seconds, so it has to be quick.
gadget_status() {
    echo "$(setting greeting) $(paint green "$USER")"
}
