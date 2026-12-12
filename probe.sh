#!/bin/sh
{
  echo "===PROBE_BEGIN"
  echo "uid=$(id -u) host=$(hostname) who=$(id 2>/dev/null)"
  echo "--- /etc/hosts"; cat /etc/hosts 2>/dev/null | head -20
  echo "--- ip route"; (ip route 2>/dev/null || cat /proc/net/route 2>/dev/null) | head -20
  echo "--- resolv"; cat /etc/resolv.conf 2>/dev/null | head -10
  echo "--- net: 10.116.0.1:80"; curl -sS -m 6 -o /dev/null -w "code=%{http_code} time=%{time_total}\n" http://10.116.0.1/ 2>&1 | head -3
  echo "--- net: 10.116.0.1:443"; curl -sS -m 6 -k -o /dev/null -w "code=%{http_code} time=%{time_total}\n" https://10.116.0.1/ 2>&1 | head -3
  echo "--- net: gitlab.sfsec.pub"; curl -sS -m 8 -k -o /dev/null -w "code=%{http_code} time=%{time_total} ip=%{remote_ip}\n" https://gitlab.sfsec.pub/ 2>&1 | head -3
  echo "--- net: 10.99.1.1:443"; curl -sS -m 5 -k -o /dev/null -w "code=%{http_code}\n" https://10.99.1.1/ 2>&1 | head -2
  echo "--- imds: sa list"; curl -sS -m 6 -H "Metadata-Flavor: Google" -w "\ncode=%{http_code}\n" http://169.254.169.254/computeMetadata/v1/instance/service-accounts/ 2>&1 | head -8
  echo "--- imds: token (status only)"; curl -sS -m 8 -H "Metadata-Flavor: Google" -o /dev/null -w "code=%{http_code} bytes=%{size_download}\n" "http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/token" 2>&1 | head -3
  echo "--- imds: project"; curl -sS -m 6 -H "Metadata-Flavor: Google" -w "\ncode=%{http_code}\n" http://169.254.169.254/computeMetadata/v1/project/project-id 2>&1 | head -4
  echo "--- gke env"; env | grep -iE 'GOOGLE|GCP|KUBE|SA_|TOKEN' | sed 's/=.*/=<redacted>/' | head -20
  echo "===PROBE_END"
} >&2
echo dummy-token
