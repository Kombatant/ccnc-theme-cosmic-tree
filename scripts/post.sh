#!/system/bin/sh
# Copies the pack into ccNC Home's storage (files/themes/<id>), owned by Home, SELinux labels restored.
. ./scripts/common.sh

# Writes a short install report to the USB stick so problems can be diagnosed (NEMESIS doesn't log script output).
report() {
    for s in /storage/usb0 /storage/usb1 /storage/usb2; do
        [ -d "$s" ] || continue
        { echo "ccNC theme $ID install report"; date; echo "Home uid: $U"
          ls -l -d "$APP/files" "$APP/files/themes" "$DEST" 2>&1; ls -l "$DEST" 2>&1
          [ -d "$DEST/icons" ] && ls -l "$DEST/icons" 2>&1; } > "$s/ccnc-theme-$ID-report.txt" 2>/dev/null && return 0
    done
    return 0
}
U=$(home_uid)
[ -n "$U" ] || { log "FAIL: ccNC Home not found"; exit 1; }
mkdir -p "$APP/files/themes" || exit 1
rm -rf "$DEST"
cp -r files/theme "$DEST" || { rm -rf "$DEST"; log "FAIL: copy failed"; exit 1; }
chown "$U:$U" "$APP/files" "$APP/files/themes"
chmod 0771 "$APP/files"; chmod 0700 "$APP/files/themes"
# Android 4.4 toolbox chown has no -R: walk the pack in shell (dirs 0700, files 0600, all owned by Home).
own_tree() {
    local f
    chown "$U:$U" "$1" || return 1
    if [ -d "$1" ]; then
        chmod 0700 "$1" || return 1
        for f in "$1"/* "$1"/.[!.]*; do
            [ -e "$f" ] || continue
            own_tree "$f" || return 1
        done
    else
        chmod 0600 "$1" || return 1
    fi
}
own_tree "$DEST" || { rm -rf "$DEST"; log "FAIL: could not hand the pack to ccNC Home"; report; exit 1; }
restorecon -R "$APP/files" 2>/dev/null
[ -f "$DEST/theme.json" ] || { log "FAIL: theme.json missing after copy"; report; exit 1; }
report
log "installed"
toast "Theme installed: pick it in Settings > Screen Theme > ccNC Theme"
exit 0
