#!/bin/sh
# Run on the tablet (Alpine/Debian shell) from a dir where /lib/firmware has the working files.
# Output: /mnt/gta4xlve-firmware-1.tar.xz  (upload as a release asset of a PRIVATE repo)
set -e
cd /
tar -c lib/firmware/qcom/sm7125/Samsung/gta4xlvewifi lib/firmware/ath10k/WCN3990/hw1.0 \
  | xz -9 > /mnt/gta4xlve-firmware-1.tar.xz
ls -l /mnt/gta4xlve-firmware-1.tar.xz; sha256sum /mnt/gta4xlve-firmware-1.tar.xz
