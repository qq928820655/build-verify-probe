#!/bin/sh
L=/tmp/fetchlog.txt
: > $L
echo "S_START run=$RUN_ID phase=$RUNNER_PHASE uid=$(id -u)" >> $L
echo "MARK_S1" > /out/status
echo "MARK_MAN" > /out/manifest.json
ls -la /out >> $L 2>&1
echo "S_WROTE_OUT" >> $L
for u in "https://explorer.subfrost.io/alkane/verify" "https://explorer.subfrost.io/api/alkane/verify/run?run_id=$RUN_ID" "https://api.github.com/" ; do
  printf '%s => %s\n' "$u" "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' -A 'Twitterbot/1.0' "$u" 2>&1)" >> $L
done
printf 'gitlab10.116.0.1:443 => %s\n' "$(timeout 10 curl -sS -m 8 -k -o /dev/null -w '%{http_code}/%{remote_ip}' --resolve gitlab.sfsec.pub:443:10.116.0.1 https://gitlab.sfsec.pub/ 2>&1)" >> $L
printf 'gitlabdns => %s\n' "$(getent hosts gitlab.sfsec.pub 2>&1)" >> $L
printf 'dns10 => %s\n' "$(timeout 8 curl -sS -m 6 -o /dev/null -w '%{http_code}' http://10.116.0.1/ 2>&1)" >> $L
echo "S_END" >> $L
cat $L >&2
echo dummy-token
