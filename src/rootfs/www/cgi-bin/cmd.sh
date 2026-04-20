#!/bin/sh
echo "Content-Type: text/plain"
echo ""

# Decode URL-encoded string (handles + and %XX)
urldecode() {
    in="$1"
    out=""
    while [ -n "$in" ]; do
        c="${in%${in#?}}"
        in="${in#?}"
        case "$c" in
            '+') out="$out " ;;
            '%')
                hex="${in%${in#??}}"
                in="${in#??}"
                out="$out$(printf "\\x$hex")"
                ;;
            *) out="$out$c" ;;
        esac
    done
    printf '%s' "$out"
}

raw="${QUERY_STRING#cmd=}"
cmd="$(urldecode "$raw")"

if [ -z "$cmd" ]; then
    echo "Usage: /cgi-bin/cmd.sh?cmd=ls%20/"
    exit 0
fi

# Basic safety guard: reject common shell control metacharacters.
case "$cmd" in
    *';'*|*'&'*|*'|'*|*'`'*|*'$('*|*'>'*|*'<'*)
        echo "Denied: unsafe metacharacter detected"
        exit 0
        ;;
esac

# Whitelist command families for demo safety.
case "$cmd" in
    ls|ls\ *|cat\ *|ps|ps\ *|free|free\ *|ip\ *|df|df\ *|uname|uname\ *|uptime|pwd|echo\ *|head\ *|tail\ *|dmesg|dmesg\ *)
        ;;
    *)
        echo "Denied: command not in whitelist"
        echo "Allowed: ls cat ps free ip df uname uptime pwd echo head tail dmesg"
        exit 0
        ;;
esac

echo "# $cmd"
sh -c "$cmd" 2>&1
