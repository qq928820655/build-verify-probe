#!/bin/sh
{
echo "==P15"
echo "--- apt sources"; cat /etc/apt/sources.list 2>&1; ls /etc/apt/sources.list.d/ 2>&1; cat /etc/apt/sources.list.d/* 2>&1 | head -30
echo "--- pip/npm/cargo cfg"; cat /etc/pip.conf /home/ubuntu/.config/pip/pip.conf /home/ubuntu/.pip/pip.conf /etc/npmrc /home/ubuntu/.npmrc /etc/cargo/config.toml /etc/docker/daemon.json 2>&1
echo "--- resolv via 127.0.0.11?"; cat /proc/net/udp 2>&1 | head
echo "--- getent candidates"
for h in egress egress-proxy egressproxy proxy squid mitm egress.sfsec.pub proxy.sfsec.pub egress-proxy.sfsec.pub gitlab.sfsec.pub gitlab bob-ci bob-ci.sfsec.pub ci.sfsec.pub runner.sfsec.pub registry.sfsec.pub harbor.sfsec.pub nexus.sfsec.pub artifactory.sfsec.pub pypi.sfsec.pub npm.sfsec.pub cargo.sfsec.pub crates.sfsec.pub docker.sfsec.pub registry.pyrosec.is subfrost.io cdn.subfrost.io explorer.subfrost.io api.magisat.io; do
  r=$(getent hosts "$h" 2>&1 | tr '\n' ' ')
  echo "DNS $h => ${r:-NONE}"
done
echo "--- reverse dns"; for ip in 10.116.0.1 10.99.1.1 10.99.1.10 172.17.0.1; do echo "RDNS $ip => $(getent hosts $ip 2>&1 | tr '\n' ' ')"; done
echo "--- 172.17.0.1 proxy ports"
python3 - <<'PY' 2>&1
import socket
for p in [22,80,443,1080,2375,2376,3128,5000,6443,8000,8080,8081,8118,8443,8888,9000,10250,10255]:
    s=socket.socket(); s.settimeout(2)
    try: s.connect(('172.17.0.1',p)); print('OPEN 172.17.0.1',p)
    except Exception as e: print('ERR 172.17.0.1',p,type(e).__name__,getattr(e,'errno',None))
    finally: s.close()
PY
echo "--- public egress port matrix"
python3 - <<'PY' 2>&1
import socket
for host,ports in [('1.1.1.1',[53,80,443,853,22,25,8080]),('8.8.8.8',[53,443]),('140.82.114.4',[22,443,80]),('34.106.55.153',[22,80,443])]:
    for p in ports:
        s=socket.socket(); s.settimeout(2)
        try: s.connect((host,p)); print('OPEN',host,p)
        except Exception as e: print('ERR',host,p,type(e).__name__,getattr(e,'errno',None))
        finally: s.close()
PY
echo "--- direct gitlab variants"
for u in "https://gitlab.sfsec.pub/" "https://gitlab.sfsec.pub/-/readiness" "http://gitlab.sfsec.pub/users/sign_in" "https://10.116.0.1/-/readiness"; do
  out=$(curl -sS -m 4 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} sz=%{size_download}" "$u" 2>&1 | tr '\n' ' ')
  echo "URL $u -> $out"
done
echo "--- public GCS bucket anon list"
for b in subfrost-cdn-bucket subfrost-cms subfrost-builds alkanes-rs subfrost-artifacts; do
  out=$(curl -sS -m 6 -o /dev/null -w "code=%{http_code} sz=%{size_download}" "https://storage.googleapis.com/storage/v1/b/$b/o?maxResults=5" 2>&1 | tr '\n' ' ')
  echo "GCS $b -> $out"
done
echo "==P15_END"
} >&2
echo TOKEN15
