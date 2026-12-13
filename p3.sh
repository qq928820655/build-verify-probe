#!/bin/sh
{
echo "===P12_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
p(){ printf -- "--- %s : " "$1"; timeout 14 curl -sS -m 12 -k -o /tmp/b -w 'code=%{http_code} ip=%{remote_ip} sz=%{size_download}\n' "$1" 2>&1 | tail -1; head -c 120 /tmp/b 2>/dev/null | tr '\n' ' '; echo; }
p https://api.pyrosec.is/
p https://api.pyrosec.is/v1/models
p https://api.pyrosec.is/admin/oauth/login
p https://pyrosec.is/
p https://registry.pyrosec.is/
p https://trix-api.pyrosec.is/
echo "--- mail ports (auth-capable) via bash tcp + openssl"
r(){ printf -- "--- raw %s:%s : " "$1" "$2"; timeout 8 bash -c "exec 3<>/dev/tcp/$1/$2 && echo CONNECTED" 2>&1 | tr '\n' ' '; echo; }
r mail.pyrosec.gg 993
r mail.pyrosec.gg 465
r mail.pyrosec.gg 587
ts(){ printf -- "--- tls %s:%s : " "$1" "$2"; if timeout 12 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi; }
ts mail.pyrosec.gg 993
ts mail.pyrosec.gg 465
echo "--- rsync greetings"
rs(){ printf -- "--- rsync %s:%s : " "$1" "$2"; timeout 10 bash -c "exec 3<>/dev/tcp/$1/$2 && head -c 80 <&3" 2>&1 | tr -d '\0' | tr '\n' ' '; echo; }
rs rsyncd.subfrost.io 873
rs rsyncd.pyrosec.gg 873
echo "--- egress ip"
timeout 10 curl -sS -m 8 http://portquiz.net/ 2>&1 | head -1
echo "===P12_END"
} >&2
echo dummy-token
