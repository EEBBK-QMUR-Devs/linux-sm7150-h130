#!/bin/sh
# 在 Android 运行时执行（设备需通过 USB 连接，adb 可用）。
# 拉取 GPU 固件、WLAN 校准文件与实时设备树，供 mainline 使用。
set -e
OUT=${1:-/tmp/from-android}
mkdir -p "$OUT/firmware" "$OUT/dt"
adb root >/dev/null 2>&1 || true
for f in a618_gmu.bin a615_zap.mbn a615_zap.mdt a615_zap.b00 a615_zap.b01 a615_zap.b02 \
         bdwlan.bin regdb.bin wlanmdsp.mbn modemuw.jsn; do
  adb pull "/vendor/firmware/$f" "$OUT/firmware/$f" 2>/dev/null || true
done
adb shell 'cd /proc/device-tree && tar czf /data/local/tmp/live-dt.tgz . 2>/dev/null' || true
adb pull /data/local/tmp/live-dt.tgz "$OUT/dt/live-dt.tgz" 2>/dev/null || true
adb shell 'dmesg | grep -iE "dsi|panel|mdss|adreno|gmu|zap" ' > "$OUT/dmesg-display.txt" 2>/dev/null || true
ls -lR "$OUT" | head -40
