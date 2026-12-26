#!/bin/bash
# Runs tools/lan_transfer_test.tscn as a host and two joining machines on this computer, on one clock: the Admiral's
# role passing on, and the game moving to another machine when the host's goes (GDD 4N, 4O).
# Run from infall-godot/:   tools/lan_transfer_test.sh [folder for the logs]
cd "$(dirname "$0")/.."
out=${1:-tools/out/lan-transfer}
mkdir -p "$out"
export START_AT=$(($(date +%s) + 3))
ROLE=host timeout 60 godot --headless --path . tools/lan_transfer_test.tscn > "$out/host.txt" 2>&1 &
ROLE=heir timeout 60 godot --headless --path . tools/lan_transfer_test.tscn > "$out/heir.txt" 2>&1 &
ROLE=follower timeout 60 godot --headless --path . tools/lan_transfer_test.tscn > "$out/follower.txt" 2>&1
wait
grep -h "PASS\|FAIL\|note: The host\|note: .*Admiral" "$out/host.txt" "$out/heir.txt" "$out/follower.txt"
heir=$(grep "^STATE" "$out/heir.txt"); follower=$(grep "^STATE" "$out/follower.txt")
echo "heir:     $heir"; echo "follower: $follower"
if [ -n "$heir" ] && [ "$heir" == "$follower" ] && grep -q "^\[host\] PASS$" "$out/host.txt" && grep -q "^\[heir\] PASS$" "$out/heir.txt" && grep -q "^\[follower\] PASS$" "$out/follower.txt"; then echo "LAN TRANSFER: PASS"; else echo "LAN TRANSFER: FAIL"; fi
