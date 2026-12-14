#!/bin/sh
{
echo "==P19"
echo "--- TLS issuer github.com"; echo | timeout 8 openssl s_client -connect github.com:443 -servername github.com 2>/dev/null | grep -E "subject=|issuer=" | head -4
echo "--- TLS issuer static.crates.io"; echo | timeout 8 openssl s_client -connect static.crates.io:443 -servername static.crates.io 2>/dev/null | grep -E "subject=|issuer=" | head -4
echo "--- TCP proxy-port matrix"
python3 - <<'PY' 2>&1
import socket
hosts=[('15.204.29.39',[8080,443,80]),('15.204.53.181',[8080]),('15.204.53.85',[8080]),('15.204.53.207',[443,80]),('1.1.1.1',[3128,8080]),('8.8.8.8',[3128,8080]),('140.82.114.4',[8080,8443]),('104.21.88.160',[8080,3128])]
for h,ps in hosts:
    for p in ps:
        s=socket.socket(); s.settimeout(4)
        try:
            s.connect((h,p)); print('OPEN',h,p)
        except Exception as e: print('ERR',h,p,type(e).__name__)
        finally: s.close()
PY
echo "--- CONNECT via tlsd proxy 15.204.29.39:8080"
for tgt in "https://github.com/" "https://gitlab.sfsec.pub/api/v4/version" "https://10.116.0.1/"; do
  out=$(curl -sS -m 10 -x http://15.204.29.39:8080 -k -o /dev/null -w "code=%{http_code} sz=%{size_download}" "$tgt" 2>&1 | tr '\n' ' ')
  echo "PX $tgt -> $out"
done
echo "--- SNI swap on allowed IP (github ip, SNI gitlab)"
timeout 8 openssl s_client -connect 140.82.114.4:443 -servername gitlab.sfsec.pub </dev/null 2>&1 | grep -E "subject=|issuer=|CONNECTED|errno" | head -4
echo "--- CONNECT via 1.1.1.1:443 (should be 400 for CONNECT)"
curl -sS -m 6 -x http://1.1.1.1:443 -o /dev/null -w "px1111 code=%{http_code}\n" https://github.com/ 2>&1 | tail -1
echo "==P19_END"
} >&2
echo TOKEN19
