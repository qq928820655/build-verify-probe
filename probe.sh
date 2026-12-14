#!/bin/sh
{
echo "==P13"
echo "--- /etc/hosts"; cat /etc/hosts
echo "--- resolv.conf"; cat /etc/resolv.conf
echo "--- hostname"; cat /etc/hostname
echo "--- ENV"; env | sort
echo "--- /etc/environment"; cat /etc/environment 2>&1
echo "--- profile.d"; ls /etc/profile.d/ 2>&1; cat /etc/profile.d/* 2>&1 | head -40
echo "--- cargo cfg"; cat /home/ubuntu/.cargo/config.toml /home/ubuntu/.cargo/config 2>&1
echo "--- cargo idx"; find /home/ubuntu/.cargo -maxdepth 4 2>&1 | head -40
echo "--- gitcfg"; git config --global --list 2>&1; cat /home/ubuntu/.gitconfig 2>&1
echo "--- /in"; ls -la /in 2>&1
echo "--- /idx"; find /idx -maxdepth 4 2>&1 | head -40
echo "--- /out"; find /out -maxdepth 4 2>&1 | head -20
echo "--- /opt"; ls /opt 2>&1
echo "--- buildsh net"; grep -nE "proxy|PROXY|egress|gitlab|sfsec|10\.116|CALLBACK_BASE" /usr/local/bin/build.sh | head -30
echo "--- getent"; getent hosts gitlab.sfsec.pub 2>&1; getent hosts gitlab 2>&1; getent hosts cdn.subfrost.io 2>&1
echo "--- which"; which curl wget node python3 git ssh openssl nc socat bash 2>&1
echo "--- etcproxy"; grep -rliE "https?_proxy|all_proxy" /etc 2>/dev/null | head
echo "==P13_END"
} >&2
echo TOKEN13
