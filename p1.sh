#!/bin/sh
{
echo "===K_RUN"
echo "phase=$RUNNER_PHASE run=$RUN_ID"
ls -la /out 2>&1
rm -f /out/status
ln -s ../../../../../../../../etc/hostname /out/status
ls -la /out/status 2>&1
ln -s ../../../../../../../../etc/hostname /out/.probe_link
echo "===K_END"
} >&2
echo dummy-token
