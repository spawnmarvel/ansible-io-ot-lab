#!/bin/bash
# Version: 1.0.0
# Start a temporary socat TCP relay from port 8080 on this host to zabbix01 port 80.

setsid socat TCP-LISTEN:8080,bind=0.0.0.0,fork,reuseaddr TCP:10.68.68.5:80 >/tmp/socat-8080.log 2>&1 < /dev/null &
echo "socat started with PID $!"
echo "Run pkill -f "TCP-LISTEN:8080" (or pkill -x socat to stop all socat processes) on ansiblectr01."
echo "Verification: Run pgrep -a socat and confirm no socat processes remain."