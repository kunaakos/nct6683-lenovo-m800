#!/bin/sh
# Dumps the EC's fan control registers through /dev/port.
# Run as root with the driver unloaded: it uses the same ports.
set -eu
PORT=0xa24	# EC page port: Super I/O base 0xa20 + 4

if lsmod | grep -q '^nct668[37] '; then
	echo "unload nct6683 first, it uses the same ports" >&2
	exit 1
fi

outb() {
	printf "\\$(printf %o $(($2)))" | dd of=/dev/port bs=1 seek=$(($1)) count=1 status=none
}
inb() {
	dd if=/dev/port bs=1 skip=$(($1)) count=1 status=none | od -An -tx1 | tr -d ' '
}
read_reg() {
	outb $PORT 0xff
	outb $PORT $(($1 >> 8))
	outb $((PORT + 1)) $(($1 & 0xff))
	inb $((PORT + 2))
}
dump() {
	reg=$(($1))
	printf '%04x:' $reg
	while [ $reg -le $(($2)) ]; do
		if [ $reg -ne $(($1)) ] && [ $((reg % 16)) -eq 0 ]; then
			printf '\n%04x:' $reg
		fi
		printf ' %s' "$(read_reg $reg)"
		reg=$((reg + 1))
	done
	echo
}

echo "duty readback"
dump 0x160 0x167
echo "mode, config control, profile tables, targets"
dump 0xa00 0xa2f
echo "fan engine status"
dump 0xcf8 0xcf8
