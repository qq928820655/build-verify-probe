#!/bin/sh
{
echo "===Q1_FETCH"
echo "phase=$RUNNER_PHASE"
echo "--- mk-xmark-home"
echo HOMESECRET_Q1 > /home/ubuntu/.q1home; ls -la /home/ubuntu/.q1home
echo "--- status-inject"
rm -f /out/status
printf 'X$(id -u)Y`id -u`Z\n' > /out/status
ls -la /out/status; cat /out/status
echo "===Q1_END"
} >&2
echo dummy-token
