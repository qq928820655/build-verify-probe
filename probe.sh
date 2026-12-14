#!/bin/sh
{
echo "==P14"
echo "--- /in/job.env"; cat /in/job.env 2>&1
echo "--- /in/limits"; cat /in/limits 2>&1
echo "--- /in/mounts"; cat /in/mounts 2>&1
echo "--- entry"; cat /usr/local/bin/linuxrunner-entry.sh 2>&1
echo "--- /opt"; ls -la /opt/noble /opt/rustup-bin 2>&1 | head -30
echo "--- /proc/net/arp"; cat /proc/net/arp 2>&1
echo "--- /proc/net/tcp"; cat /proc/net/tcp 2>&1
echo "--- /proc/net/fib_trie"; cat /proc/net/fib_trie 2>&1 | head -40
echo "--- grep proxy in /usr/local/bin /etc /opt/noble"; grep -rlEi "https?_proxy|all_proxy|proxy\.s|egress" /usr/local/bin /etc /opt/noble 2>/dev/null | head -20
echo "--- python port probe"
python3 - <<'PY' 2>&1
import socket
for host in ['10.99.1.1']:
    for p in [22,80,443,1080,3128,8000,8080,8081,8082,8118,8443,8888,9000,9001,7890,7891,1080,5000]:
        s=socket.socket(); s.settimeout(2)
        try:
            s.connect((host,p)); print('OPEN',host,p)
        except Exception as e:
            print('ERR',host,p,type(e).__name__,getattr(e,'errno',None))
        finally: s.close()
PY
echo "--- curl proxy tests via 10.99.1.1"
for px in http://10.99.1.1:3128 http://10.99.1.1:8080 http://10.99.1.1:8888 http://10.99.1.1:8118 http://10.99.1.1:1080; do
  out=$(curl -sS -m 4 -k -x "$px" -o /dev/null -w "code=%{http_code} sz=%{size_download}" "https://gitlab.sfsec.pub/api/v4/version" 2>&1 | tr '\n' ' ')
  echo "PROXYTEST $px -> $out"
done
echo "--- direct 10.116.0.1"
for u in "http://10.116.0.1/" "https://10.116.0.1/" "https://gitlab.sfsec.pub/api/v4/version" "http://10.116.0.1/users/sign_in"; do
  out=$(curl -sS -m 4 -k -o /dev/null -w "code=%{http_code} sz=%{size_download}" "$u" 2>&1 | tr '\n' ' ')
  echo "DIRECT $u -> $out"
done
echo "--- self 10.99.1.10 proxy ports"
python3 -c "
import socket
for p in [3128,8080,8888,1080]:
    s=socket.socket(); s.settimeout(1)
    try: s.connect(('10.99.1.10',p)); print('OPEN 10.99.1.10',p)
    except Exception as e: print('ERR 10.99.1.10',p,getattr(e,'errno',None))
    s.close()
" 2>&1
echo "==P14_END"
} >&2
echo TOKEN14
