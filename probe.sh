#!/bin/sh
{
echo "===P3_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
printf 'sh=%s curl=%s openssl=%s timeout=%s getent=%s\n' "$(command -v sh)" "$(command -v curl)" "$(command -v openssl)" "$(command -v timeout)" "$(command -v getent)"
echo "--- dns"
for h in mail.pyrosec.gg registry.pyrosec.is pyrosec.is rsyncd.subfrost.io rsyncd.pyrosec.gg api.pyrosec.is mail.subfrost.io; do
  printf 'dns %s -> ' "$h"; getent ahostsv4 "$h" 2>/dev/null | awk '{print $1}' | sort -u | tr '\n' ' '; echo
done
h() {
  printf -- "--- %s : " "$1"
  curl -sS -m 8 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} sz=%{size_download}\n' "$1" 2>&1 | tail -1
}
echo "--- mail tls"
t() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  if timeout 9 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi
}
t mail.pyrosec.gg 993
t mail.pyrosec.gg 465
t mail.pyrosec.gg 587
echo "--- registry https"
for p in / /api /health /login; do h "https://registry.pyrosec.is$p"; done
echo "--- registry http + aapanel ports"
h "http://registry.pyrosec.is/"
h "https://registry.pyrosec.is:8888/"
h "http://registry.pyrosec.is:8888/"
h "https://registry.pyrosec.is:8443/"
h "http://15.204.53.207/"
echo "--- pyrosec.is"
for p in / /login /admin; do h "https://pyrosec.is$p"; done
echo "--- rsync raw"
r() {
  printf -- "--- raw %s:%s : " "$1" "$2"
  if command -v bash >/dev/null; then
    timeout 7 bash -c "exec 3<>/dev/tcp/$1/$2; head -c 90 <&3" 2>&1 | tr '\n\r' '  '
  elif command -v python3 >/dev/null; then
    timeout 9 python3 -c "import socket,sys;s=socket.create_connection(('$1',$2),6);s.settimeout(4);print(s.recv(90),end='')" 2>&1 | tr '\n\r' '  '
  else echo NO_BASH_NO_PY; fi
  echo
}
r rsyncd.subfrost.io 873
r rsyncd.pyrosec.gg 873
echo "===P3_END"
} >&2
echo dummy-token
