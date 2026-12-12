#!/bin/sh
{
  echo "===CHK11_BEGIN"
  echo "uid=$(id -u) gid=$(id -g) host=$(hostname) pwd=$(pwd) d=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "-- egress test"
  for u in https://example.com/ https://api.github.com/ https://explorer.subfrost.io/robots.txt https://mainnet.subfrost.io/; do
    printf -- "-- %s : " "$u"
    curl -sS -m 8 -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$u" 2>&1 | head -1
  done
  echo "-- writable test"
  for d in /out /home/ubuntu /root /tmp; do
    f=$d/.c11.$$; if echo x > "$f" 2>/dev/null; then echo "$d WRITABLE"; rm -f "$f"; else echo "$d READONLY"; fi
  done
  echo "-- iface"; ip -o addr 2>/dev/null | cut -c1-120
  echo "===CHK11_END"
} >&2
echo dummy-token
