#!/bin/sh
echo "Content-Type: text/plain"
echo ""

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

raw="${QUERY_STRING#path=}"
path="$(urldecode "$raw")"
[ -z "$path" ] && path="/etc/init.d/rcS"

case "$path" in
    /*) ;;
    *) echo "Denied: path must be absolute"; exit 0 ;;
esac

case "$path" in
    *".."*) echo "Denied: .. is not allowed"; exit 0 ;;
esac

if [ ! -f "$path" ]; then
    echo "Not a file: $path"
    exit 0
fi

echo "# head -n 200 $path"
sed -n '1,200p' "$path"
