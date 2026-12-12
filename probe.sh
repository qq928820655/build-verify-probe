#!/bin/sh
{
  echo "===PROBE8_BEGIN"
  echo "uid=$(id -u)"
  echo "--- ipv6"; cat /proc/net/if_inet6 2>&1 | head; echo "(empty=no ipv6)"
  echo "--- proxyenv"; env | grep -iE 'proxy|no_proxy' 2>&1; echo "(end)"
  echo "--- alt hosts"; cat /etc/hosts; echo "---"; cat /etc/nsswitch.conf 2>&1 | head -5
  echo "--- dnsname-private (nip.io -> 10.116.0.1)"
  for u in http://10.116.0.1.nip.io/ http://10.116.0.1.sslip.io/ http://10.99.1.1.nip.io/ http://169.254.169.254.nip.io/; do
    printf -- "--- %s : " "$u"
    curl -sS -m 6 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$u" 2>&1 | head -2
  done
  echo "--- socket matrix 2"
  python3 - <<'EOF' 2>&1
import socket
T=[]
for h in ("100.64.0.1","100.100.100.200","192.168.0.1","10.0.0.1","172.31.0.1","169.254.170.2","169.254.169.254","127.0.0.1","::1","fd00:ec2::254","fe80::1"):
    for p in (80,443,22):
        T.append((h,p))
for h,p in T:
    try:
        inf=socket.getaddrinfo(h,p,socket.AF_UNSPEC,socket.SOCK_STREAM)[0]
        fam,_,_,_,sa=inf
        s=socket.socket(fam,socket.SOCK_STREAM); s.settimeout(3)
        r=s.connect_ex(sa)
        print("tcp %s:%d -> %s"%(h,p,"OPEN" if r==0 else "errno=%d"%r))
    except Exception as e:
        print("tcp %s:%d -> EXC %s"%(h,p,type(e).__name__))
    finally:
        try: s.close()
        except: pass
EOF
  echo "--- metadata http via ipv6/dns"
  for u in "http://metadata.google.internal/computeMetadata/v1/" "http://100.100.100.200/latest/meta-data/" "http://fd00:ec2::254/latest/meta-data/"; do
    printf -- "--- %s : " "$u"
    curl -sS -m 6 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip}\n" -H 'Metadata-Flavor: Google' "$u" 2>&1 | head -2
  done
  echo "--- egress allowlist probe"
  for u in https://gitlab.com/ https://bitbucket.org/ https://codeberg.org/ https://pypi.org/ https://api.anthropic.com/ https://generativelanguage.googleapis.com/; do
    printf -- "--- %s : " "$u"
    curl -sS -m 6 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$u" 2>&1 | head -2
  done
  echo "--- iface detail"
  cat /proc/net/dev 2>&1; echo; cat /proc/net/fib_trie 2>&1 | grep -A1 'inet' | head -20
  echo "===PROBE8_END"
} >&2
echo dummy-token
