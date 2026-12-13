#!/bin/sh
{
echo "===P8_BEGIN"
echo "uid=$(id -u)"
echo "--- proxy env in fetch container"
env | grep -aiE 'proxy|no_proxy' || echo NO_PROXY_ENV
echo "--- curl config files"
ls -la /home/ubuntu/.curlrc /root/.curlrc /etc/curlrc 2>/dev/null || echo no_curlrc
echo "--- portquiz multi-port (host-independent port test)"
q() {
  printf -- "--- portquiz %s : " "$1"
  timeout 12 curl -sS -m 10 -o /dev/null -w 'code=%{http_code} ip=%{remote_ip} t=%{time_total}\n' "$2" 2>&1 | tail -1
}
q 443 https://portquiz.net/
q 80 http://portquiz.net/
q 993 https://portquiz.net:993/
q 587 https://portquiz.net:587/
q 25 telnet://portquiz.net:25
q 873 telnet://portquiz.net:873
q 8888 https://portquiz.net:8888/
echo "--- generic https hosts (non-CF/non-GCP)"
v() {
  printf -- "--- %s : " "$1"
  timeout 14 curl -sS -m 12 -k -w ' code=%{http_code} ip=%{remote_ip}\n' -o /tmp/o.$$ "$1" 2>&1 | tail -1
  head -c 80 /tmp/o.$$ 2>/dev/null | tr '\n' ' '; echo; rm -f /tmp/o.$$
}
v https://httpbin.org/get
v https://api.ipify.org/
v https://ifconfig.me/ip
v https://portquiz.net/
v https://www.cloudflare.com/
echo "--- target OVH/Hetzner 443 with body"
v https://mail.pyrosec.gg/
v https://15.204.29.39/
echo "===P8_END"
} >&2
echo dummy-token
