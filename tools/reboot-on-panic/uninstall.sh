#!/bin/sh
rm -f /etc/sysctl.d/90-panic-reboot.conf
echo "Config removed, but default value will not take effect until a reboot. Set manually with \`sysctl -w kernel.panic=0\`."
