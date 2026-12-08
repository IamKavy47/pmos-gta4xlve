#!/bin/sh
# Read-only hardware survey for the Galaxy Tab S6 Lite 2022 on postmarketOS.
# Run as root:  sudo sh hwcheck.sh
# Writes the report to the SD card (/mnt/linux-tab/reports/hwreport.txt) when it is mounted, else /tmp/hwreport.txt
OUT=/tmp/hwreport.txt
[ -d /mnt/linux-tab/reports ] && OUT=/mnt/linux-tab/reports/hwreport.txt
mount -t debugfs none /sys/kernel/debug 2>/dev/null
sec() { echo; echo "=== $* ==="; }
{
echo "hwcheck $(date -u)"; uname -a; uptime
sec "systemd"; systemctl is-system-running; systemctl --failed --no-legend --no-pager
sec "dmesg errors and warnings (last 80)"; dmesg -l err,warn | tail -80
sec "deferred probes (devices still waiting for a driver or supplier)"; cat /sys/kernel/debug/devices_deferred 2>&1 | head -40
sec "DISPLAY: drm"; ls -l /sys/class/drm 2>&1 | head -20; for c in /sys/class/drm/card*-*; do echo "$c status=$(cat $c/status 2>/dev/null) enabled=$(cat $c/enabled 2>/dev/null)"; cat $c/modes 2>/dev/null | head -3; done
sec "DISPLAY: framebuffer + backlight"; cat /sys/class/graphics/fb*/name 2>&1; ls /dev/dri /dev/fb* 2>&1
for b in /sys/class/backlight/*; do echo "$b brightness=$(cat $b/brightness) max=$(cat $b/max_brightness)"; done 2>&1
dmesg | grep -iE "panel|dsi|dpu|msm_drm|backlight|hx83102|isl98608|simple-framebuffer|fb0" | tail -25
sec "TOUCH + INPUT devices"; grep -E "^N: Name|^H: Handlers" /proc/bus/input/devices
dmesg | grep -iE "himax|hx83102|touch|input:" | tail -12
sec "BATTERY + CHARGER"; for p in /sys/class/power_supply/*; do echo "-- $p"; for f in type status capacity voltage_now current_now temp online present health; do [ -r $p/$f ] && echo "$f=$(cat $p/$f 2>/dev/null)"; done; done
dmesg | grep -iE "sm5714|charger|fuel|battery|fg" | tail -12
sec "AUDIO"; cat /proc/asound/cards 2>&1; aplay -l 2>&1 | head -20
dmesg | grep -iE "q6|asoc|snd|sound|tas2562|wcd938|lpass|soundwire|apr|gpr" | tail -30
sec "BLUETOOTH"; ls /sys/class/bluetooth 2>&1; command -v hciconfig >/dev/null && hciconfig -a 2>&1 | head -12; command -v bluetoothctl >/dev/null && timeout 5 bluetoothctl list 2>&1
dmesg | grep -iE "bluetooth|hci0|qca|wcn399|serdev|btqca" | tail -15; ls -l /lib/firmware/qca 2>&1 | head
sec "GPU"; ls -l /dev/dri 2>&1; dmesg | grep -iE "adreno|a6xx|a615|gpu|gmu|zap|kgsl|venus" | tail -15
sec "USB / TYPE-C / OTG"; ls /sys/class/udc /sys/class/typec /sys/class/usb_role 2>&1; for u in /sys/class/udc/*; do echo "$u state=$(cat $u/state)"; done
cat /sys/class/usb_role/*/role 2>&1 | head; dmesg | grep -iE "dwc3|usb|typec|tcpm|ccic|extcon|phy" | tail -15
sec "SENSORS (iio) + THERMAL + CPUFREQ"; ls /sys/bus/iio/devices 2>&1
for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done 2>/dev/null | head -20
for c in /sys/devices/system/cpu/cpu[0-7]; do echo "$(basename $c) $(cat $c/cpufreq/scaling_cur_freq 2>/dev/null)"; done
sec "REMOTEPROCS"; for r in /sys/class/remoteproc/remoteproc*; do echo "$r $(cat $r/name) $(cat $r/state)"; done
sec "loaded modules"; lsmod | head -40
sec "IPA / modem related"; dmesg | grep -iE "ipa|qmi|modem|rmtfs|tqftp|pd-mapper" | tail -12
} > "$OUT" 2>&1
echo "report written to $OUT ($(wc -l < "$OUT") lines)"
