#!/usr/bin/env bash
# Read-only check, inside the single-output Aurelius guest after login.
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $(systemd-detect-virt) =~ ^(kvm|qemu)$ ]] || fail "Run inside the guest"
systemctl --user is-active --quiet quickshell || fail "Quickshell service inactive"
[[ $(quickshell ipc -c aurelius call aurelius ping) == aurelius-desktop ]] || fail "Unexpected shell"
[[ -z $(hyprctl configerrors) ]] || fail "Check hyprctl configerrors"
layers=$(hyprctl layers)
check_layer() {
    local count
    count=$(grep -c "namespace: aurelius-$1," <<< "$layers" || true)
    [[ $count == "$2" ]] || fail "Expected $2 $1 layers, found $count"
}
check_layer wallpaper 1
check_layer bar 1
if [[ $(aurelius-settings get dock.visibility) == off ]]; then
    check_layer dock 0
else
    check_layer dock 1
fi
clients=$(hyprctl clients)
[[ $clients != *"class: org.quickshell"* ]] || fail "Close the windowed preview"
top=$(aurelius-settings get bar.height)
if [[ $(aurelius-settings get bar.layout) != full ]]; then
    top=$((top+9))
fi
monitors=$(hyprctl monitors)
[[ $monitors == *"reserved: 0 $top 0 0"* ]] || fail "Expected only $top px reserved above tiles"
echo "Native shell passed with $top px reserved"
