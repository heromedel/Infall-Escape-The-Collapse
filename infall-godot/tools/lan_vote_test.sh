#!/bin/bash
# Runs tools/lan_vote_test.tscn as a host and a client on this computer, on one clock: votes on an event's choices
# and on pausing (GDD 4H, 4L, 4M). Run from infall-godot/:   tools/lan_vote_test.sh [folder for the two logs]
cd "$(dirname "$0")/.."
out=${1:-tools/out/lan-vote}
mkdir -p "$out"
export START_AT=$(($(date +%s) + 3))
ROLE=host timeout 80 godot --headless --path . tools/lan_vote_test.tscn > "$out/host.txt" 2>&1 &
ROLE=client timeout 80 godot --headless --path . tools/lan_vote_test.tscn > "$out/client.txt" 2>&1
wait
grep -h "PASS\|FAIL" "$out/host.txt" "$out/client.txt"
if grep -q "^\[host\] PASS$" "$out/host.txt" && grep -q "^\[client\] PASS$" "$out/client.txt"; then echo "LAN VOTE: PASS"; else echo "LAN VOTE: FAIL"; fi
