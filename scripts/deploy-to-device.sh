#!/bin/sh
# 用法: HOST=root@192.168.1.18 ./deploy-to-device.sh
set -e
HOST=${HOST:?set HOST=root@ip}
DIR=$(cd "$(dirname "$0")/.." && pwd)
scp "$DIR/dtb/05-mapfix.dtb" "$HOST:/tmp/sm7150-uki.dtb"
ssh "$HOST" 'mkdir -p /mnt/esp; mount /dev/sda13 /mnt/esp; cp /tmp/sm7150-uki.dtb /mnt/esp/sm7150-uki.dtb; sync'
echo "DTB deployed; reboot to apply"
