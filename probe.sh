#!/bin/sh
{
echo "===P6_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
echo "--- openssl positive control"
ts() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  out=$(timeout 12 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1)
  if echo "$out" | grep -aq 'BEGIN CERTIFICATE'; then
    echo "TLS_OK $(echo "$out" | grep -a 'subject=' | head -1)"
  else
    echo "TLS_FAIL $(echo "$out" | grep -aiE 'connect|error|alert' | head -1)"
  fi
}
ts github.com 443
ts explorer.subfrost.io 443
ts api.pyrosec.is 443
ts cdn.pyrosec.gg 443
ts mail.pyrosec.gg 443
echo "--- https reachability matrix"
v() {
  printf -- "--- %s : " "$1"
  timeout 14 curl -sS -m 12 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} t=%{time_total}\n' "$1" 2>&1 | tail -1
}
v https://github.com/
v https://explorer.subfrost.io/robots.txt
v https://api.pyrosec.is/
v https://cdn.pyrosec.gg/dist/
v https://www.google.com/
v https://1.1.1.1/
v https://example.com/
v https://api.github.com/
echo "--- raw tcp matrix (443/80/873/25/993)"
b() {
  printf -- "--- tcp %s:%s : " "$1" "$2"
  timeout 10 curl -sS -m 8 "telnet://$1:$2" 2>&1 | head -c 120 | tr '\n\r' '  '
  echo
}
b github.com 443
b 1.1.1.1 443
b 15.204.53.207 443
b 15.204.53.207 80
b gmail-smtp-in.l.google.com 25
b imap.gmail.com 993
b rsyncd.subfrost.io 873
echo "--- egress ip"
v "https://api.ipify.org/?format=text"
echo "===P6_END"
} >&2
echo dummy-token
