#!/bin/sh
set -e
cd "$(dirname "$0")"
install -m 755 nct6683-pwm-full.sh /usr/local/sbin/
install -D -m 644 nct6683-failsafe.conf /etc/systemd/system/coolercontrold.service.d/nct6683-failsafe.conf
systemctl daemon-reload
