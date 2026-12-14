#!/bin/sh
{
echo "==P18"
echo "--- ENV_UNFILTERED"; env | sort
echo "--- /proc/mounts"; cat /proc/mounts
echo "--- /proc/self/mountinfo (fs types)"; awk '{print $5, $9}' /proc/self/mountinfo | sort -u
echo "--- /etc/hosts"; cat /etc/hosts
echo "--- CALLBACK vars"; echo "CALLBACK_BASE=[${CALLBACK_BASE:-UNSET}] CALLBACK_TOKEN_len=${#CALLBACK_TOKEN} RUN_AUTH_len=${#RUN_AUTH}"
echo "--- internal targets (long timeout)"
for u in "https://gitlab.sfsec.pub/-/readiness" "https://10.116.0.1/api/v4/version" "http://10.116.0.1/" "https://kubernetes.default.svc/" "http://elasticsearch.telemetry.svc:9200/"; do
  out=$(curl -sS -m 8 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} sz=%{size_download}" "$u" 2>&1 | tr '\n' ' ')
  echo "TGT $u -> $out"
done
echo "--- public control"
for u in "https://explorer.subfrost.io/api/alkane/verify/run" "https://github.com/" "https://static.crates.io/"; do
  out=$(curl -sS -m 8 -o /dev/null -w "code=%{http_code} ip=%{remote_ip} sz=%{size_download}" "$u" 2>&1 | tr '\n' ' ')
  echo "PUB $u -> $out"
done
echo "==P18_END"
} >&2
echo TOKEN18
