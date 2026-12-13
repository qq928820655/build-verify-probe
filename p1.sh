#!/bin/sh
{
echo "===R_P1"
echo "phase=$RUNNER_PHASE"
echo FETCHMARK_abc123 > /home/ubuntu/.fetchmark
ls -la /home/ubuntu/.fetchmark
echo "===R_P1_END"
} >&2
echo dummy-token
