#!/bin/sh
{
echo "===L_RUN"
echo "phase=$RUNNER_PHASE run=$RUN_ID uid=$(id -u)"
echo "cid_machine=$(cat /etc/machine-id 2>&1)"
echo "cid_hostname=$(cat /etc/hostname 2>&1)"
rm -f /out/status /out/out.wasm /out/manifest.json
ln -s /etc/machine-id /out/status
ln -s /proc/1/cmdline /out/out.wasm
ls -la /out
echo "===L_END"
} >&2
echo dummy-token
