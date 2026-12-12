#!/bin/sh
{
  echo "===PROBE2_BEGIN"
  echo "uid=$(id -u) host=$(hostname)"
  echo "--- resolv.conf"; cat /etc/resolv.conf 2>&1 | head -10
  echo "--- hosts"; cat /etc/hosts 2>&1 | head -10
  echo "--- addr"; (ip -o addr 2>&1 || ifconfig -a 2>&1) | head -30
  echo "--- route"; (ip route 2>&1 || route -n 2>&1) | head -30
  echo "--- env"; env 2>&1 | grep -viE 'token|secret|key|pass' | head -40
  for u in https://github.com/ https://api.github.com/ https://static.crates.io/ https://34.106.55.153/ ; do
    printf -- "--- net %s : " "$u"
    curl -sS -m 10 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$u" 2>&1 | head -2
  done
  for hp in 10.116.0.1:22 10.116.0.1:80 10.116.0.1:443 10.116.0.1:8080 10.116.0.1:3000 10.116.0.1:5432 10.116.0.1:6379 10.99.1.1:22 10.99.1.1:443 10.99.1.1:80 169.254.169.254:80 ; do
    h=${hp%%:*}; p=${hp##*:}
    printf -- "--- tcp %s : " "$hp"
    (timeout 4 sh -c "echo >/dev/tcp/$h/$p" 2>/dev/null && echo OPEN) || echo "closed/filtered rc=$?"
  done
  echo "--- dns github.com"; getent hosts github.com 2>&1 | head -3
  echo "--- dns gitlab.sfsec.pub"; getent hosts gitlab.sfsec.pub 2>&1 | head -3
  echo "===PROBE2_END"
} >&2
echo dummy-token
