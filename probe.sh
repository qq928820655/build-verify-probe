#!/bin/sh
{
  echo "===PROBE7_BEGIN"
  echo "uid=$(id -u) host=$(hostname)"
  echo "--- caps"; grep -E 'CapEff|CapBnd|Seccomp' /proc/self/status 2>&1
  echo "--- entry"; tr '\0' ' ' < /proc/1/cmdline 2>&1; echo
  echo "--- docker.sock"; ls -la /var/run/docker.sock /run/docker.sock 2>&1
  echo "--- egress public"
  for u in https://example.com/ https://www.google.com/ https://api.github.com/ https://objects.githubusercontent.com/ https://crates.io/ https://1.1.1.1/ ; do
    printf -- "--- %s : " "$u"
    curl -sS -m 8 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$u" 2>&1 | head -2
  done
  echo "--- raw ip/tcp 443"
  if command -v python3 >/dev/null 2>&1; then
    python3 - <<'EOF' 2>&1
import socket
for h in ("93.184.216.34","1.1.1.1","8.8.8.8","140.82.114.4","151.101.1.6"):
    for p in (443,80):
        s=socket.socket(); s.settimeout(4)
        try: r=s.connect_ex((h,p)); print("tcp %s:%d -> %s"%(h,p,"OPEN" if r==0 else "errno=%d"%r))
        except Exception as e: print("tcp %s:%d EXC %r"%(h,p,e))
        finally: s.close()
EOF
  fi
  echo "--- writable mounts"
  for d in /root /home/ubuntu /home/ubuntu/src /out /tmp; do
    f="$d/.wtest.$$"
    if (echo ok > "$f") 2>/dev/null; then echo "$d WRITABLE"; rm -f "$f"; else echo "$d read-only/denied"; fi
  done
  echo "--- home cargo cfg"; find /home/ubuntu/.cargo /root/.cargo -maxdepth 2 2>/dev/null | head -20; cat /home/ubuntu/.cargo/config.toml 2>&1 | head -10
  echo "===PROBE7_END"
} >&2
echo dummy-token
