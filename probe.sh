#!/bin/sh
{
echo "===P7_BEGIN"
echo "uid=$(id -u)"
ts() {
  printf -- "--- tls %s:%s sniname=%s : " "$1" "$2" "$3"
  out=$(timeout 12 openssl s_client -connect "$1:$2" -servername "$3" </dev/null 2>&1)
  if echo "$out" | grep -aq 'BEGIN CERTIFICATE'; then echo "TLS_OK $(echo "$out" | grep -a 'subject=' | head -1)"; else echo "TLS_FAIL"; fi
}
echo "--- OVH peers 443 (discriminate destination vs port)"
ts 15.204.53.207 443 registry.pyrosec.is
ts 15.204.29.39 443 wss-1.asilos.ltd
ts 15.204.52.93 443 internal-api.subfrost.io
ts 15.204.53.151 443 internal-api.subfrost.io
ts 15.204.47.119 443 internal-api.subfrost.io
ts 136.113.83.129 443 rsyncd.pyrosec.gg
ts 34.26.44.149 443 rsyncd.subfrost.io
ts 34.118.232.215 443 subfrost.io
echo "--- non-443 control on working 443 host"
printf -- "--- tcp 15.204.29.39:8080 : "; timeout 9 curl -sS -m 7 telnet://15.204.29.39:8080 2>&1 | head -c 90 | tr '\n\r' ' '; echo
echo "--- host header / resolve variants on 15.204.53.207"
v() {
  printf -- "--- %s : " "$*"
  timeout 14 curl -sS -m 12 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} t=%{time_total}\n' "$@" 2>&1 | tail -1
}
v --resolve mail.pyrosec.gg:443:15.204.53.207 https://mail.pyrosec.gg/
v --resolve registry.pyrosec.is:443:15.204.53.207 https://registry.pyrosec.is/
v --resolve pyrosec.is:443:15.204.53.207 https://pyrosec.is/
v https://rsyncd.pyrosec.gg/
v https://34.26.44.149/
echo "--- egress ip direct"
v https://ifconfig.me/ip
echo "===P7_END"
} >&2
echo dummy-token
