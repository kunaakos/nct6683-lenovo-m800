#!/bin/sh
# Fail-safe: write 255 (full duty) to every writable pwm of the nct6683 hwmon device.
# Used as ExecStopPost= for fan control software
found=0
for d in /sys/class/hwmon/hwmon*; do
	[ "$(cat "$d/name" 2>/dev/null)" = nct6683 ] || continue
	for f in "$d"/pwm[0-9]; do
		[ -w "$f" ] || continue
		found=1
		if echo 255 > "$f"; then
			echo "nct6683-pwm-full: $f = 255"
		else
			echo "nct6683-pwm-full: FAILED to write $f" >&2
		fi
	done
done
[ "$found" = 1 ] || echo "nct6683-pwm-full: no writable nct6683 pwm found (driver unloaded: firmware in control)"
exit 0
