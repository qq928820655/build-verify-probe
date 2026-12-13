#!/bin/sh
{
echo "===C5_FETCH"
echo "phase=$RUNNER_PHASE uid=$(id -u)"
echo "--- build.sh-cargo"
grep -nE 'cargo (fetch|build|metadata)|--locked|--offline|wasm32|build\.rs|RUSTFLAGS|CARGO_TARGET|cargo_args|CARGO_' /usr/local/bin/build.sh | head -60
echo "--- build.sh-out"
grep -nE 'RUNNER_OUT|/out|out\.wasm|manifest|status|docker|podman|nsenter|virsh|mkfs|qemu' /usr/local/bin/build.sh | head -60
echo "--- build.sh-top"
sed -n '1,60p' /usr/local/bin/build.sh
echo "--- write-marker"
echo STAGEMARK > /home/ubuntu/.stage_marker && ls -la /home/ubuntu/.stage_marker
echo INMARK > /out/.inmark && ls -la /out/.inmark
echo "===C5_FETCH_END"
} >&2
echo dummy-token
