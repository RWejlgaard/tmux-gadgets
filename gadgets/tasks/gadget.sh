. "$ROOT/lib/system.sh"

NAME="Tasks"
LABEL="TODO:"
CATEGORY="Other"
ABOUT="Open tasks in a text file, with a task on each line. Red if one is overdue. Works with todo.txt files and Markdown lists, and with due:2026-12-31 in a task."
MENU="Tick them off and add new ones"
MENU_SIZE=76x24
SETTINGS=(
    "file|File|text|~/todo.txt"
)

# Prints "<number of the line> <overdue|today|later|-> <text>" for each open task, with the
# most urgent ones first
list_tasks() {
    awk -v today="$(date +%Y-%m-%d)" '
        # Empty lines, headings, and what is done
        /^[ \t]*$/ || /^#/ || /^x / || /^[ \t]*[-*+] \[[xX]\]/ { next }
        {
            text = $0; sub(/^[ \t]*([-*+] (\[ \] )?)?/, "", text)
            due = "-"
            if (match(text, /due:[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) {
                date = substr(text, RSTART + 4, 10)
                due = date < today ? "overdue" : (date == today ? "today" : "later")
            }
            order = due == "overdue" ? 0 : (due == "today" ? 1 : 2)
            print order, NR, due, text
        }' "$(expand_path "$(setting file)")" 2>/dev/null | sort -s -n -k 1,1 | cut -d ' ' -f 2-
}

gadget_status() {
    local total overdue today
    read -r total overdue today < <(list_tasks | awk '
        { n[$2]++ } END { print NR, n["overdue"] + 0, n["today"] + 0 }')
    if [ "$overdue" -gt 0 ]; then paint red "$overdue overdue"
    elif [ "$today" -gt 0 ]; then paint yellow "$today today"
    elif [ "$total" -gt 0 ]; then echo "$total"
    fi
}
