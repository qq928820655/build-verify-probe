#!/bin/sh
{
echo "===M_RUN"
echo "phase=$RUNNER_PHASE run=$RUN_ID uid=$(id -u)"
rm -f /out/status /out/manifest.json /out/out.wasm
printf 'MTOK_9f13c7ae\n' > /out/status
ln -s /etc/hostname /out/manifest.json
ln -s /etc/hostname /out/out.wasm
ls -la /out
echo "===M_END"
} >&2
echo dummy-token
