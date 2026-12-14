#!/bin/sh
{
echo "==P20"
echo "--- raw /dev/tcp to internal (5s)"
for hp in "10.116.0.1 22" "10.116.0.1 443" "10.116.0.1 80" "10.116.0.1 8080" "10.99.1.1 80"; do
  set -- $hp
  timeout 6 bash -c "echo > /dev/tcp/$1/$2" 2>&1 && echo "TCP_OPEN $1:$2" || echo "TCP_FAIL $1:$2 rc=$?"
done
echo "--- route table"
cat /proc/net/route
echo "--- /etc/hosts freeze check"; grep -c "index.crates.io" /etc/hosts
echo "--- hostname"; hostname; cat /etc/hostname
echo "--- ipv6 internal"; timeout 5 curl -sS -m 5 -k -o /dev/null -w "v6 code=%{http_code}\n" "https://[fd00::1]/" 2>&1 | tail -1
echo "==P20_END"
} >&2
echo TOKEN20
