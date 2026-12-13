#!/bin/sh
{
echo "===P9_BEGIN"
echo "uid=$(id -u)"
ts() {
  printf -- "--- tls %s:%s sni=%s : " "$1" "$2" "$3"
  out=$(timeout 12 openssl s_client -connect "$1:$2" -servername "$3" </dev/null 2>&1)
  if echo "$out" | grep -aq 'BEGIN CERTIFICATE'; then echo "TLS_OK $(echo "$out" | grep -a 'subject=' | head -1)"; else echo "TLS_FAIL"; fi
}
echo "--- OVH AS16276 control"
ts www.ovh.com 443 www.ovh.com
ts ovhcloud.com 443 ovhcloud.com
echo "--- more 15.204 hosts"
ts 15.204.53.181 443 registry.pyrosec.is
ts 15.204.85.22 443 pyrosec.is
ts 15.204.65.50 443 pyrosec.is
ts 15.204.53.207 443 registry.pyrosec.is
echo "--- DoH resolution"
d() {
  printf -- "--- doh %s : " "$1"
  timeout 12 curl -sS -m 10 "https://dns.google/resolve?name=$1&type=$2" 2>&1 | tr '\n' ' ' | head -c 420
  echo
}
d registry.pyrosec.is A
d pyrosec.is A
d mail.pyrosec.gg A
d rsyncd.pyrosec.gg A
d rsyncd.subfrost.io A
d mail.pyrosec.gg MX
d pyrosec.gg MX
d pyrosec.is A
echo "--- api.pyrosec.is body"
timeout 12 curl -sS -m 10 -k -i https://api.pyrosec.is/ 2>&1 | head -c 500 | tr '\n' '|'; echo
echo "--- cdn.pyrosec.gg paths"
for p in /dist/ /dist/chadwick-cli/latest/manifest.json /releases/; do
  printf -- "--- %s : " "$p"
  timeout 12 curl -sS -m 10 -k -o /dev/null -w '%{http_code} %{size_download}\n' "https://cdn.pyrosec.gg$p" 2>&1 | tail -1
done
echo "===P9_END"
} >&2
echo dummy-token
