#!/bin/sh
{
echo "==P16"
echo "--- build.sh 1-80"; sed -n '1,80p' /usr/local/bin/build.sh
echo "--- build.sh proxy/cargo/registry/oras lines"; grep -nE "proxy|PROXY|oras|registry|REGISTRY|ssl|cert|CA|gitlab|sfsec|github|CARGO_NET|offline" /usr/local/bin/build.sh | head -60
echo "--- oras strings"; strings /usr/local/bin/oras 2>/dev/null | grep -iE "proxy\.|registry|sfsec|gitlab|http" | head -30
echo "--- custom CA"; ls -la /usr/local/share/ca-certificates 2>&1; ls /etc/ssl/certs | grep -iE "sfsec|proxy|mitm|local" 2>&1; grep -l "SFSEC\|sfsec" /etc/ssl/certs/* 2>/dev/null | head
echo "--- root tree"; ls -la /root 2>&1; find /root -maxdepth 4 2>&1 | head -80
echo "--- home tree"; find /home/ubuntu -maxdepth 3 2>&1 | head -80
echo "--- /var/tmp /tmp"; ls -la /tmp /var/tmp 2>&1
echo "--- getent tlsd"; for h in tlsd tlsd.sfsec.pub tlsd.pyrosec.gg tlsfetch.sfsec.pub bob-ci.sfsec.pub; do echo "DNS $h => $(getent hosts $h 2>&1 | tr '\n' ' ')"; done
echo "--- tlsd proxy 15.204.29.39:8080 CONNECT tests"
for tgt in "gitlab.sfsec.pub:443" "10.116.0.1:443" "github.com:443"; do
  out=$(curl -sS -m 8 -x http://15.204.29.39:8080 -o /dev/null -w "code=%{http_code} sz=%{size_download}" "https://$tgt/" 2>&1 | tr '\n' ' ')
  echo "PROXY15 $tgt -> $out"
done
echo "--- tlsd proxy to gitlab api via proxy"
curl -sS -m 10 -x http://15.204.29.39:8080 -k "https://gitlab.sfsec.pub/api/v4/version" -w "\nHTTP %{http_code} %{size_download}\n" 2>&1 | head -c 400
echo
echo "--- other proxy candidates from target"
for px in http://15.204.53.181:8080 http://15.204.53.85:8080; do
  out=$(curl -sS -m 6 -x $px -o /dev/null -w "code=%{http_code}" "https://github.com/" 2>&1 | tr '\n' ' ')
  echo "PROXY $px github -> $out"
done
echo "==P16_END"
} >&2
echo TOKEN16
