#!/bin/sh
exec 2>&1
echo "===P2_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
echo "--- tools"
for t in curl openssl python3 bash timeout nc getent rsync dig nslookup host; do printf '%s=' $t; command -v $t || echo MISSING; done
echo "--- dns"
for h in mail.pyrosec.gg registry.pyrosec.is pyrosec.is rsyncd.subfrost.io rsyncd.pyrosec.gg api.pyrosec.is; do printf 'dns %s -> ' $h; getent ahostsv4 $h 2>/dev/null | awk '{print $1}' | sort -u | tr '\n' ' '; echo; done
hit() {
  u="$1"; shift
  printf -- "--- %s : " "$u"
  code=$(curl -sS -m 12 -k -o /tmp/b.$$ -w '%{http_code} ip=%{remote_ip} t=%{time_total} sz=%{size_download}' "$@" "$u" 2>/tmp/e.$$)
  echo "$code $(head -c 180 /tmp/b.$$ | tr '\n\r' '  ') #ERR $(head -c 100 /tmp/e.$$ | tr '\n' ' ')"
  rm -f /tmp/b.$$ /tmp/e.$$
}
echo "--- http st alwart admin"
for p in / /api/health /api/auth /api/principal /api/account /api/mailbox /api/server/status /.well-known/mta-sts.txt; do hit "https://mail.pyrosec.gg$p"; done
echo "--- http registry"
for p in / /api /admin /login /health; do hit "https://registry.pyrosec.is$p"; done
for p in / /api /health; do hit "http://registry.pyrosec.is$p"; done
hit "http://15.204.53.207/"
echo "--- aapanel ports"
for pp in 8888 8443 7800 9999 8080; do hit "https://registry.pyrosec.is:$pp/"; hit "http://registry.pyrosec.is:$pp/"; done
echo "--- pyrosec.is"
for p in / /admin /login /console /oauth/authorize /api/v1/chadwick/enroll; do hit "https://pyrosec.is$p"; done
echo "--- raw tcp rsync"
rg() {
  printf -- "--- raw %s:%s : " "$1" "$2"
  timeout 9 bash -c "exec 3<>/dev/tcp/$1/$2; head -c 120 <&3" 2>&1 | tr '\n\r' '  '
  echo
}
rg rsyncd.subfrost.io 873
rg rsyncd.pyrosec.gg 873
echo "--- tls handshakes mail"
tl() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  out=$( (echo Q | timeout 12 openssl s_client -connect "$1:$2" -servername "$1" 2>&1) )
  echo "$out" | grep -aE 'CONNECTED|Protocol *:|Cipher *:|subject=|issuer=|Verify return code|alert|error|BANNER' | head -6 | tr '\n' ' '
  echo
  echo "$out" | grep -aq 'BEGIN CERTIFICATE' && echo "TLS_OK_$2" || echo "TLS_FAIL_$2"
}
tl mail.pyrosec.gg 993
tl mail.pyrosec.gg 465
tl mail.pyrosec.gg 587
echo "===P2_END"
echo dummy-token
