#!/bin/sh
# Run as root, with fan control software stopped. Loads build/nct6683.ko,
# writes every pwm, unloads it and loads the installed nct6683 again.
set -eu
cd "$(dirname "$0")/.."

echo "The BIOS fan profile must be set to Full Speed for this test."

fail=0
hwmon() {
	for d in /sys/class/hwmon/hwmon*; do
		if [ "$(cat "$d/name")" = nct6683 ]; then echo "$d"; fi
	done
}
readback() {
	for p in "$h"/pwm[0-9]; do printf '%s ' "$(cat "$p")"; done
}
check() {
	got=$(readback)
	if [ "$got" = "$1" ]; then
		echo "ok:   $2 ($got)"
	else
		echo "FAIL: $2: expected $1, got $got"
		fail=1
	fi
}

modprobe -r nct6683
insmod build/nct6683.ko
h=$(hwmon)
start=$(readback)
echo "start: $start"

for val in 96 128 170 220 255 128; do
	for p in "$h"/pwm[0-9]; do echo $val > "$p"; done
	sleep 3
	check "$(echo "$start" | sed "s/[0-9][0-9]*/$val/g")" "pwm* = $val"
done

rmmod nct6683
insmod build/nct6683.ko
h=$(hwmon)
sleep 3
check "$start" "unload hands control back"

rmmod nct6683
modprobe nct6683
exit $fail
