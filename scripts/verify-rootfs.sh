#!/usr/bin/env bash
# Proof step: fail unless telephony actually landed in the built image.
# Usage: verify-rootfs.sh <deploy-dir>
set -u
DEPLOY="${1:?deploy dir required}"
fail=0
check() { # description, test-result
    if [ "$2" -eq 0 ]; then echo "OK   $1"; else echo "FAIL $1"; fail=1; fi
}

MANIFEST=$(find "$DEPLOY" -name 'asteroid-image-rubyfish*.manifest' | head -1)
[ -n "$MANIFEST" ] && grep -q '^ofono ' "$MANIFEST"; check "ofono in image manifest ($MANIFEST)" $?

ROOTFS=$(find "$DEPLOY" -name 'asteroid-image-rubyfish*.rootfs.ext4' | head -1)
[ -n "$ROOTFS" ]; check "rootfs ext4 present ($ROOTFS)" $?
BOOT=$(find "$DEPLOY" -name 'asteroid-rubyfish-boot.img' | head -1)
[ -n "$BOOT" ]; check "boot img present ($BOOT)" $?

if [ -n "$ROOTFS" ] && command -v debugfs >/dev/null; then
    dump() { debugfs -R "cat $1" "$ROOTFS" 2>/dev/null; }
    dump /etc/bluetooth/main.conf | grep -q 'ControllerMode = dual'
    check "main.conf ControllerMode=dual" $?
    dump /etc/pulse/default.pa | grep -q 'headset=ofono'
    check "default.pa headset=ofono" $?
    dump /etc/asteroid/machine.conf | grep -q 'HAS_MICROPHONE = true'
    check "machine.conf HAS_MICROPHONE=true" $?
    dump /etc/asteroid/machine.conf | grep -q 'HAS_SPEAKER = true'
    check "machine.conf HAS_SPEAKER=true" $?
    debugfs -R 'stat /usr/sbin/ofonod' "$ROOTFS" 2>/dev/null | grep -q 'Inode:'
    check "ofonod binary in rootfs" $?
else
    echo "FAIL debugfs/rootfs unavailable for content checks"; fail=1
fi
exit $fail
