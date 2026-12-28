LIST_ENTER=""
LIST_EMPTY="No unread mail."

# Subjects can be written as =?UTF-8?Q?...?=
decode() {
    if has perl; then
        perl -CO -MEncode -ne 'chomp; print eval { decode("MIME-Header", $_) } // $_, "\n"'
    else
        cat
    fi
}

# Prints "<from> <tab> <subject>" for the newest ones
list_unread() {
    local query file
    query=$(setting query)
    case "$(mail_source)" in
        notmuch)
            notmuch search --limit=50 -- "tag:unread${query:+ and ($query)}" 2>/dev/null |
                sed -E 's/^thread:[^ ]+ +[^[]*\[[^]]*\] //; s/ \([^()]*\)$//; s/; /\t/'
            ;;
        mu) mu find --nocolor --sortfield=date --reverse --maxnum=50 --fields $'f\ts' "flag:unread and not flag:trashed${query:+ and ($query)}" 2>/dev/null ;;
        *)
            # The names start with the time
            unread_files | awk -F/ '{ print $NF "\t" $0 }' | sort -rn | head -n 50 | cut -f 2- | while IFS= read -r file; do
                awk '
                    /^\r?$/ { exit }
                    # A long line goes on with a space in front
                    /^[ \t]/ { if (key != "") { sub(/^[ \t]+/, " "); value[key] = value[key] $0 }; next }
                    { key = tolower($1); if (key == "from:" || key == "subject:") { sub(/^[^:]*: */, ""); value[key] = $0 } else key = "" }
                    END { gsub(/[\t\r]/, " ", value["from:"]); gsub(/[\t\r]/, " ", value["subject:"]); print value["from:"] "\t" value["subject:"] }' "$file"
            done | decode
            ;;
    esac
}

items() {
    local from subject i=0
    while IFS=$'\t' read -r from subject; do
        i=$((i + 1))
        from=${from%% <*}
        from=${from//\"/}
        printf '%s\t3\t%-24s %s\n' "$i" "${from:0:24}" "${subject:-(no subject)}"
    done < <(list_unread)
}

REFRESH=10
list_menu
