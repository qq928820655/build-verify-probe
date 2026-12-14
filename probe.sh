#!/bin/sh
exec 2>&1
echo "==P12"
echo "--- /etc/hosts"; cat /etc/hosts
echo "--- /etc/resolv.conf"; cat /etc/resolv.conf
echo "--- /etc/hostname"; cat /etc/hostname
echo "--- ENV"; env | sort
echo "--- /etc/environment"; cat /etc/environment
echo "--- profile.d"; ls -la /etc/profile.d/; for f in /etc/profile.d/*; do echo "## $f"; cat "$f"; done
echo "--- cargo cfg ls"; ls -la /home/ubuntu/.cargo/ /home/ubuntu/.cargo/registry/ /home/ubuntu/.cargo/registry/index/ 2>&1
echo "--- cargo cfg"; cat /home/ubuntu/.cargo/config.toml /home/ubuntu/.cargo/config /home/ubuntu/.cargo/registry/index/*/config.json 2>&1
echo "--- gitcfg"; git config --global --list 2>&1; cat /home/ubuntu/.gitconfig 2>&1
echo "--- /in"; ls -la /in 2>&1
echo "--- /idx"; find /idx -maxdepth 4 2>&1
echo "--- /out"; find /out -maxdepth 4 2>&1
echo "--- /opt"; ls -la /opt 2>&1
echo "--- build.sh net/proxy"; grep -nE "proxy|PROXY|egress|gitlab|sfsec|10\.116|http\.proxy|CALLBACK_BASE|curl " /usr/local/bin/build.sh | head -50
echo "--- getent"; getent hosts gitlab.sfsec.pub 2>&1; getent hosts gitlab 2>&1; getent hosts sfsec.pub 2>&1; getent hosts cdn.subfrost.io 2>&1
echo "--- which"; which curl wget node python3 python git ssh openssl nc socat bash 2>&1
echo "--- /etc grep proxy"; grep -rliE "https?_proxy|all_proxy" /etc 2>/dev/null | head
echo "==P12_END"
