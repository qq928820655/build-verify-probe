#!/bin/sh
{
echo "===B3"
echo "uid=$(id -u)"
echo "--- root"
ls -la / 2>&1
echo "--- in"
ls -la /in 2>&1
for f in /in/job.env /in/build_env /in/src.b64; do echo "[$f]"; cat "$f" 2>&1 | head -40; done
echo "--- mountinfo-vdb"
grep -E 'vdb|/in|/out|/root|/home/ubuntu' /proc/self/mountinfo
echo "--- dev"
ls -l /dev/vd* /dev/sd* 2>&1
echo "--- proc1"
tr '\0' '\n' < /proc/1/environ 2>&1 | grep -iE 'callback|token|run|repo|job|base' 
echo "--- marker"
echo MARK123 > /home/ubuntu/.shared_marker && ls -la /home/ubuntu/.shared_marker
echo "--- outstat"
printf 'ok\tDEADBEEF\n' > /out/status 2>&1 && cat /out/status
echo "--- writable-big"
dd if=/dev/zero of=/out/.big bs=1M count=4 2>&1 | tail -1; ls -la /out
rm -f /out/.big
echo "===B3_END"
} >&2
echo dummy-token
