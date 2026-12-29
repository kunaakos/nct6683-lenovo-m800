#!/bin/sh
set -e
cd "$(dirname "$0")"
install -m 644 90-panic-reboot.conf /etc/sysctl.d/
sysctl -p /etc/sysctl.d/90-panic-reboot.conf
