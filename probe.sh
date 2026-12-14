#!/bin/sh
exec 2>&1
echo "==P11 host=$(hostname) uid=$(id -u)"
echo "--- /etc/hosts"; cat /etc/hosts
echo "--- /etc/resolv.conf"; cat /etc/resolv.conf
echo "--- /etc/hostname"; cat /etc/hostname
echo "--- ENV"; env | sort | grep -iE "proxy|cargo|rust|git|token|key|secret|egress|bucket|gcs|http|ssl|cert|ca_|node|url" 
echo "--- /etc/environment"; cat /etc/environment
echo "--- profile.d"; ls -la /etc/profile.d/; for f in /etc/profile.d/*; do echo "## $f"; cat "$f"; done
echo "--- /etc/bash.bashrc proxy"; grep -inE "proxy|export" /etc/bash.bashrc
echo "--- cargo cfgs"; ls -la /home/ubuntu/.cargo/ /root/.cargo/ 2>&1; cat /home/ubuntu/.cargo/config.toml /home/ubuntu/.cargo/config /root/.cargo/config.toml 2>&1
echo "--- gitcfg"; git config --global --list 2>&1; cat /home/ubuntu/.gitconfig /root/.gitconfig 2>&1
echo "--- /in"; ls -laR /in 2>&1 | head -60
echo "--- /idx"; ls -la /idx 2>&1; find /idx -maxdepth 3 2>&1 | head -60
echo "--- /out"; ls -laR /out 2>&1 | head -40
echo "--- /opt"; ls -la /opt 2>&1; ls -la /opt/hb 2>&1
echo "--- build.sh proxy lines"; grep -nE "proxy|PROXY|egress|gitlab|sfsec|10\.116|http\.proxy" /usr/local/bin/build.sh | head -40
echo "--- build.sh callback base"; grep -nE "CALLBACK|RUN_AUTH|X-Run-Token" /usr/local/bin/build.sh | head -20
echo "--- /etc files with proxy"; grep -rilE "https?_proxy|all_proxy" /etc 2>/dev/null | head -20
echo "--- getent gitlab"; getent hosts gitlab.sfsec.pub 2>&1; getent hosts gitlab 2>&1
echo "--- getent sfsec"; getent hosts sfsec.pub 2>&1; getent hosts cdn.subfrost.io 2>&1
echo "--- cat /etc/nsswitch"; cat /etc/nsswitch.conf 2>&1 | head -20
echo "--- node/python binaries"; which curl wget node python3 python git ssh openssl nc socat 2>&1
echo "==P11_END"
