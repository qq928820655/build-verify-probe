#!/bin/sh
{
echo "===P10_BEGIN"
echo "uid=$(id -u)"
echo "--- raw tcp via /dev/tcp (bash)"
r() {
  printf -- "--- raw %s:%s : " "$1" "$2"
  timeout 8 bash -c "exec 3<>/dev/tcp/$1/$2 && echo CONNECTED" 2>&1 | tr '\n' ' '
  echo
}
r 1.1.1.1 80
r 1.1.1.1 443
r 8.8.8.8 53
r 8.8.8.8 853
r 151.101.1.69 443
echo "--- https on alt ports (CF alt ports 2053/8443/2083)"
p() {
  printf -- "--- %s : " "$1"
  timeout 14 curl -sS -m 12 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} t=%{time_total}\n' "$1" 2>&1 | tail -1
}
p https://api.pyrosec.is:2053/
p https://www.cloudflare.com:8443/
p https://explorer.subfrost.io:8443/
p https://github.com:8443/
p http://portquiz.net:8080/
p https://portquiz.net:8080/
echo "--- IMAPS/SMTPS to other public providers (port allowlist check)"
ts() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  if timeout 12 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi
}
ts imap.mail.ru 993
ts outlook.office365.com 993
ts smtp.mail.ru 465
ts api.pyrosec.is 8443
echo "--- 15.204.x on 80 (tlsd reachable on 80?)"
p http://15.204.29.39/
p http://15.204.53.207/
p http://15.204.52.93/
echo "--- https to known-good 15.204 host with SNI"
p https://wss-1.asilos.ltd/healthz
p https://wss-1.asilos.ltd/ws.chadwick
echo "--- what is 13.216.200.40 (portquiz ip) port 80 body"
timeout 12 curl -sS -m 10 -i 'http://portquiz.net/' 2>&1 | head -c 300 | tr '\n' '|'; echo
echo "===P10_END"
} >&2
echo dummy-token
