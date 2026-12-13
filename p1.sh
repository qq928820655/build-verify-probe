#!/bin/sh
{
echo "===N1"
echo "phase=$RUNNER_PHASE"
rm -f /out/status
ln -s /etc/hostname /out/status
ls -la /out/status
echo "===N1_END"
} >&2
echo dummy-token
