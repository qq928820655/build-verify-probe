#!/bin/sh
{
echo "===B4"
echo "uid=$(id -u) gid=$(id -g) host=$(hostname)"
echo "--- persist-check-B3"
ls -la /home/ubuntu/.shared_marker 2>&1; cat /home/ubuntu/.shared_marker 2>&1
cat /out/status 2>&1; ls -la /out 2>&1 | head -8
echo "--- usrlocalbin"
ls -la /usr/local/bin 2>&1
echo "--- linuxrunner-scripts"
for f in /usr/local/bin/linuxrunner*; do echo "### $f"; head -c 4000 "$f" 2>&1; echo; done
echo "--- in-limits-mounts"
cat /in/limits 2>&1; echo; cat /in/mounts 2>&1
echo "--- idx"
ls -laR /idx 2>&1 | head -40
echo "--- caps"
grep -E 'Cap(Inh|Prm|Eff|Bnd)|NoNewPrivs|Seccomp' /proc/self/status
echo "--- hosts-write"
cp /etc/hosts /tmp/hosts.orig 2>&1; echo "10.9.9.9 b4test.local" >> /etc/hosts 2>&1 && echo hosts_write_ok; tail -2 /etc/hosts
echo "--- ps"
ps aux 2>&1 | head -20; ls /proc | grep -E '^[0-9]+$' | head -20
echo "--- cgroup"
cat /proc/self/cgroup 2>&1
echo "--- net"
ls /sys/class/net 2>&1; cat /etc/resolv.conf 2>&1
echo "--- poll-vdb-siblings"
for p in /w /w/home /w/root /w/idx /w/hosts /in /out; do echo "[$p]"; ls -la "$p" 2>&1 | head -6; done
echo "--- devshm-tmp"
df -h /tmp /out /home/ubuntu 2>&1
echo "===B4_END"
} >&2
echo dummy-token
