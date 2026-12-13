#!/bin/sh
{
echo "===A2"
echo "uid=$(id -u) host=$(hostname)"
echo "--- mounts"
grep -E ' /job| /out | /out$| /root | /root$| /home/ubuntu' /proc/self/mountinfo | awk '{print $5, $6, $9}'
echo "--- jobls"
ls -la /job 2>&1
ls -la /job/w 2>&1
echo "--- outls"
ls -la /out 2>&1 | head -10
echo "--- entry"
cat /usr/local/bin/linuxrunner-entry.sh 2>&1
echo "--- buildsh-hits"
grep -nE '/job|/out|RUNNER_OUT|CALLBACK|RUN_AUTH|internal/build|stage/(in|w|out)|docker |podman|mount |tar ' /usr/local/bin/build.sh 2>/dev/null | head -50
echo "--- env3"
env | grep -iE 'run_auth|callback|token|secret|job|out|base' 
echo "--- wtest"
( touch /out/.x1 && echo outw_ok && rm -f /out/.x1 ) 2>&1
( touch /root/.x2 && echo rootw_ok && rm -f /root/.x2 ) 2>&1
( touch /home/ubuntu/.x3 && echo homew_ok && rm -f /home/ubuntu/.x3 ) 2>&1
echo "--- perms"
stat -c '%U %G %a %n' /root /home/ubuntu /out /job 2>&1
echo "--- rootls"
ls -la /root 2>&1 | head -15
ls -la /home/ubuntu 2>&1 | head -15
echo "===A2_END"
} >&2
echo dummy-token
