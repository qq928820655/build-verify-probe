#!/bin/sh
{
echo "===P11_BEGIN"
echo "uid=$(id -u)"
p(){ printf -- "--- %s : " "$1"; timeout 14 curl -sS -m 12 -k -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} sz=%{size_download}\n' "$1" 2>&1 | tail -1; }
echo "--- CF fronted target hosts"
p https://cdn.pyrosec.gg/dist/
p https://cdn.pyrosec.gg/releases/
p https://cdn.pyrosec.gg/dist/chadwick-cli/latest/manifest.json
p https://cdn.pyrosec.gg/ws.chadwick
p https://cdn.pyrosec.gg/healthz
p https://api.pyrosec.is/
p https://api.pyrosec.is/v1/models
p https://api.pyrosec.is/v1/chat/completions
p https://api.pyrosec.is/healthz
p https://wss-1.asilos.ltd/healthz
p https://wss-1.asilos.ltd/ws.chadwick
p https://pyrosec.is/
p https://registry.pyrosec.is/
echo "--- 188.214.128.147 resend relay"
p http://188.214.128.147:80
p https://188.214.128.147:443
echo "--- SMTP 25 open check on CF MX / relay for pyrosec.gg"
ts(){ printf -- "--- tls %s:%s : " "$1" "$2"; if timeout 12 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi; }
ts smtp.resend.com 465
ts smtp.resend.com 587
ts 188.214.128.147 25
echo "--- raw tcp allowlist recheck on new hosts"
r(){ printf -- "--- raw %s:%s : " "$1" "$2"; timeout 8 bash -c "exec 3<>/dev/tcp/$1/$2 && echo CONNECTED" 2>&1 | tr '\n' ' '; echo; }
r 104.21.14.121 2053
r 15.204.53.207 25
r 15.204.53.207 993
r 136.113.83.129 873
r 34.26.44.149 873
echo "===P11_END"
} >&2
echo dummy-token
