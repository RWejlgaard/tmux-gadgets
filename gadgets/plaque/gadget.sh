. "$ROOT/lib/fun.sh"

NAME="Employee of the month"
LABEL="EMPLOYEE OF THE MONTH:"
CATEGORY="Fun"
ABOUT="Honours the program that has run the longest without a complaint."
MENU="The runners-up"
MENU_SIZE=58x18

# Prints "<how long> <name>", the longest first
list_veterans() {
    { ps -A -o rss= -o ppid= -o pid= -o etime= -o comm= 2>/dev/null || ps -o ppid,pid,etime,comm | sed 's/^/1 /'; } | awk '
        # Not what belongs to the kernel, which uses no memory, or the first process
        $1 > 0 && $2 != 2 && $3 > 1 && $4 ~ /[0-9]:?/ {
            time = $4; $1 = $2 = $3 = $4 = ""; sub(/^ +/, ""); sub(/.*\//, "")
            if ($0 ~ /^\(?(systemd|init|openrc|runit|launchd|elogind|udevd|\(sd-pam\))/) next
            days = 0; if (split(time, part, "-") == 2) { days = part[1]; time = part[2] }
            n = split(time, part, ":"); s = 0; for (i = 1; i <= n; i++) s = s * 60 + part[i]
            s += days * 86400
            if (s > longest[$0]) longest[$0] = s
        }
        END { for (name in longest) print longest[name], name }' | sort -k 1,1nr -k 2 | head -n 10
}

gadget_status() {
    local name
    read -r _ name < <(cached 300 list_veterans)
    [ -n "$name" ] && paint yellow "$(plain "$name")"
}
