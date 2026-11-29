#!/bin/sh
# Wait for modem/WLFW, then ensure ath10k brought up wld0; retry, then ask NM to connect.
set -u
LOG=/dev/kmsg
say() { echo "wifi-reload: $*" > "$LOG"; }

# 1. wait for modem rproc
s=unknown
for i in $(seq 1 30); do
    s=$(cat /sys/class/remoteproc/remoteproc1/state 2>/dev/null)
    [ "$s" = "running" ] && break
    sleep 2
done
say "modem state=$s"

# 2. wait for WLFW service 69 to appear in QRTR
for i in $(seq 1 30); do
    if qrtr-lookup 2>/dev/null | awk '$1==69{found=1} END{exit !found}'; then
        say "WLFW 69 present"
        break
    fi
    sleep 2
done

# 3. ensure wld0 exists, reload ath10k if needed
for i in $(seq 1 5); do
    [ -e /sys/class/net/wld0 ] && break
    say "reloading ath10k (attempt $i)"
    modprobe -r ath10k_snoc 2>/dev/null
    modprobe ath10k_snoc 2>/dev/null
    sleep 6
done

# 3b. if wld0 exists but has no carrier, bounce the link once
if [ -e /sys/class/net/wld0 ]; then
    if ! ip link show wld0 | grep -q "state UP"; then
        ip link set wld0 up 2>/dev/null
    fi
fi

# 4. connect if NetworkManager did not (fixed landscape setup uses CMCC-wld0)
if [ -e /sys/class/net/wld0 ] && command -v nmcli >/dev/null 2>&1; then
    case "$(nmcli -t -f GENERAL.STATE dev show wld0 2>/dev/null)" in
        *"100 (connected)"*) ;;
        *) nmcli con up CMCC-wld0 >/dev/null 2>&1 || nmcli dev wifi connect CMCC-fZZr ifname wld0 >/dev/null 2>&1 ;;
    esac
fi

say "done: wld0=$([ -e /sys/class/net/wld0 ] && echo present || echo missing)"
