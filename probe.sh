#!/bin/sh
{
echo "===P5_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
echo "--- positive control tls"
t() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  if timeout 12 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi
}
t imap.gmail.com 993
t smtp.gmail.com 465
t mail.pyrosec.gg 993
echo "--- banner via curl telnet (tcp connect + greeting)"
b() {
  printf -- "--- tcp %s:%s : " "$1" "$2"
  out=$(timeout 9 curl -sS -m 8 "telnet://$1:$2" 2>&1 | head -c 200 | tr '\n\r' '  ')
  echo "[$out]"
}
b mail.pyrosec.gg 25
b mail.pyrosec.gg 993
b mail.pyrosec.gg 465
b 15.204.53.207 22
b 15.204.53.207 80
b rsyncd.subfrost.io 873
b rsyncd.pyrosec.gg 873
b rsync.pyrosec.gg 873
echo "--- verbose connect failures"
v() {
  printf -- "=== curl %s\n" "$1"
  timeout 12 curl -sS -m 10 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} t=%{time_total} err=%{errormsg}\n' "$1" 2>&1 | tail -2
}
v https://registry.pyrosec.is/
v https://pyrosec.is/
v http://15.204.53.207/
v https://mail.pyrosec.gg/
v https://mail.pyrosec.gg:443/
v https://github.com/
echo "===P5_END"
} >&2
echo dummy-token
