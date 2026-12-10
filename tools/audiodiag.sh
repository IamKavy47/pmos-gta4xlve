#!/bin/sh
# Audio diagnostic for the gta4xlve speakers. Plays a short quiet-ish tone and
# records amplifier / DAPM / ALSA state while it plays. Run: sudo sh audiodiag.sh
OUT=/mnt/linux-tab/reports/audiodiag.txt
mkdir -p /mnt/linux-tab/reports 2>/dev/null || OUT=/tmp/audiodiag.txt
[ -w "$(dirname "$OUT")" ] || OUT=/tmp/audiodiag.txt
{
echo "== date"; date; uname -r
echo "== cards"; cat /proc/asound/cards
echo "== i2c bus / amp driver"; ls /sys/bus/i2c/devices/ /sys/bus/i2c/drivers/tas2562/
echo "== gpio (tas/sdz)"; grep -iE "tas|sdz|shut|spk|amp" /sys/kernel/debug/gpio
echo "== mixer: routes and amps"
amixer -c 0 sset 'QUIN_MI2S_RX Audio Mixer MultiMedia1' on >/dev/null
amixer -c 0 sset 'Left Amp Gain' 50% >/dev/null
amixer -c 0 sset 'Right Amp Gain' 50% >/dev/null
amixer -c 0 contents | grep -A4 -iE "quin|Amp|I2S|Left |Right " | head -120
echo "== BEFORE playback: amp regs 0x00-0x10"
for a in 0-004c 0-004d; do echo "-- $a"; head -17 /sys/kernel/debug/regmap/$a/registers; done
} > "$OUT" 2>&1
speaker-test -D hw:0,0 -c 2 -r 48000 -F S16_LE -t sine -f 440 -l 3 >/dev/null 2>&1 &
sleep 4
{
echo "== DURING playback: amp regs 0x00-0x10"
for a in 0-004c 0-004d; do echo "-- $a"; head -17 /sys/kernel/debug/regmap/$a/registers; done
echo "== pcm status/hw_params"
cat /proc/asound/card0/pcm0p/sub0/status /proc/asound/card0/pcm0p/sub0/hw_params
echo "== asoc dais"; cat /sys/kernel/debug/asoc/dais
echo "== dapm widgets that are on (tas/I2S/QUIN)"
grep -rH . /sys/kernel/debug/asoc/*/dapm 2>/dev/null | grep -iE "tas|quin|i2s|speaker|spk|Left|Right" | head -60
echo "== dmesg tail"; dmesg | tail -30
} >> "$OUT" 2>&1
wait
echo "== AFTER: dmesg tail" >> "$OUT"; dmesg | tail -12 >> "$OUT" 2>&1
echo "saved: $OUT ($(wc -l < "$OUT") lines)"
