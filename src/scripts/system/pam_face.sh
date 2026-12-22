#!/usr/bin/env bash
# Usage: pam_face.sh --check       succeed if the Howdy PAM module is installed
#        pam_face.sh <dest_dir>    write a face-only PAM service into dest_dir

DEST_DIR="$1"
[ -n "$DEST_DIR" ] || exit 1

module=""
for candidate in \
    /usr/lib/security/pam_howdy.so \
    /usr/lib64/security/pam_howdy.so \
    /lib/security/pam_howdy.so \
    /lib64/security/pam_howdy.so \
    /usr/lib/*/security/pam_howdy.so \
    /run/current-system/sw/lib/security/pam_howdy.so
do
    if [ -f "$candidate" ]; then
        module="$candidate"
        break
    fi
done
[ -n "$module" ] || exit 1
[ "$DEST_DIR" = "--check" ] && exit 0

mkdir -p "$DEST_DIR" || exit 1

# Kept apart from the password service: a failed scan must not reach pam_faillock,
# which would lock the account, and sudo or the login screen must not inherit it.
tmp="$(mktemp "$DEST_DIR/.serpantinum-face.XXXXXX")" || exit 1
{
    printf 'auth     required %s\n' "$module"
    printf 'account  required pam_deny.so\n'
    printf 'password required pam_deny.so\n'
    printf 'session  required pam_deny.so\n'
} > "$tmp" && mv -f "$tmp" "$DEST_DIR/serpantinum-face"
