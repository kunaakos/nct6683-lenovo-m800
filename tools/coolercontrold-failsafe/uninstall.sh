#!/bin/sh
rm -f /usr/local/sbin/nct6683-pwm-full.sh /etc/systemd/system/coolercontrold.service.d/nct6683-failsafe.conf
rmdir --ignore-fail-on-non-empty /etc/systemd/system/coolercontrold.service.d
systemctl daemon-reload
