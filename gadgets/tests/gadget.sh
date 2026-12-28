. "$ROOT/lib/system.sh"

NAME="Tests"
LABEL="TESTS:"
CATEGORY="Development"
ABOUT="The last result of the tests in the project you're in, from the file that your test tool writes: a JUnit report, or what it printed."
MENU="Which ones failed"
MENU_SIZE=84x24
SETTINGS=(
    "files|Files, seen from the top of the project|text|junit.xml report.xml test-results.xml test-results/junit.xml target/nextest/default/junit.xml build/test-results.xml test-output.txt"
)

# Prints the newest of the files in the project of the active pane
results_file() {
    local folder top file name newest="" list=()
    folder=$(current_pane '#{pane_current_path}') || return 1
    top=$(git -C "$folder" rev-parse --show-toplevel 2>/dev/null)
    while IFS= read -r name; do
        file="${top:-$folder}/$name"
        [[ "$name" = [/~]* ]] && file=$(expand_path "$name")
        [ -f "$file" ] && { [ -z "$newest" ] || [ "$file" -nt "$newest" ]; } && newest=$file
    done < <(words "$(setting files)")
    [ -n "$newest" ] && printf '%s\n' "$newest"
}

# count_results <file>: prints "<failed> <passed>"
count_results() {
    if head -c 2000 "$1" | grep -q '<testsuite'; then
        # The numbers of the outer element are totals of the ones inside, if it has them
        tr '\n' ' ' < "$1" | sed 's/</\n</g' | awk '
            function number(name, s) {
                if (!match($0, " " name "=\"[0-9]+")) return 0
                s = substr($0, RSTART, RLENGTH); sub(/.*"/, "", s); return s + 0
            }
            /^<testsuites / && / tests="/ { print number("failures") + number("errors"), number("tests"); found = 1; exit }
            /^<testsuite / { failed += number("failures") + number("errors"); tests += number("tests") }
            END { if (!found) print failed + 0, tests + 0 }' | awk '{ print $1, $2 - $1 }'
    else
        # The last line with numbers in it, like "2 failed, 118 passed"
        tail -n 200 "$1" | sed $'s/\e\\[[0-9;]*m//g' | awk '
            {
                failed = passed = ""; line = tolower($0)
                if (match(line, /[0-9]+ (tests? )?(failed|failures?|failing)/)) failed = substr(line, RSTART, RLENGTH) + 0
                if (match(line, /[0-9]+ (tests? )?(passed|passing|ok)/)) passed = substr(line, RSTART, RLENGTH) + 0
                if (failed != "" || passed != "") result = (failed + 0) " " (passed + 0)
            }
            END { print result }'
    fi
}

gadget_status() {
    local file failed passed
    file=$(results_file) || return
    read -r failed passed < <(count_results "$file")
    [ -z "$passed" ] && return
    [ "$failed" -gt 0 ] && paint red "$failed failed" || paint green "$passed passed"
}
