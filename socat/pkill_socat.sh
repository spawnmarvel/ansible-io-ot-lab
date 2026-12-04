#!/bin/bash
# Version: 1.0.0
# Stops a temporary socat TCP relay from port 8080 on this host to zabbix01 port 80.

pkill -x socat
echo "Socat stopped."
echo "Verification: Run pgrep -a socat and confirm no socat processes remain."
pgrep -a socat
echo "Socat should be stopped."