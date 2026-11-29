#!/bin/sh
# 用法: KERNEL=/path/to/linux-7.3.6 ./build-modules.sh
set -e
KERNEL=${KERNEL:-/run/media/huang1057/新加卷/kbuild/linux-7.3.6}
DIR=$(cd "$(dirname "$0")/.." && pwd)
for m in wlanpd_pdr msa_assign; do
  make -C "$KERNEL" M="$DIR/modules/$m" ARCH=arm64 LLVM=1 KBUILD_MODPOST_WARN=1 modules
done
