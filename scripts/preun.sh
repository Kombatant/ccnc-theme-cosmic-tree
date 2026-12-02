#!/system/bin/sh
# Removes the pack; if it was the theme in use, ccNC goes back to its default (ccNC Nebula).
. ./scripts/common.sh
rm -rf "$DEST"
cur=$(content query --uri content://dev.ccnc.home.theme/theme 2>/dev/null)
case "$cur" in *"theme=pack.$ID,"*|*"theme=pack.$ID") inuse=1;; *) inuse=;; esac
[ -n "$inuse" ] && content update --uri content://dev.ccnc.home.theme/theme --bind theme:s:nebula >/dev/null 2>&1
log "removed"
exit 0
