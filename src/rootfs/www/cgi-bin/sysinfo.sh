#!/bin/sh
echo "Content-Type: text/plain"
echo ""

echo "=== System Info ==="
uname -a
echo ""

echo "=== Uptime ==="
uptime
echo ""

echo "=== Memory ==="
free -h
echo ""

echo "=== Network ==="
ip addr show eth0
echo ""
ip route
