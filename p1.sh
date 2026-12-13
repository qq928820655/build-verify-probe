#!/bin/sh
{
echo "S_START phase=$RUNNER_PHASE uid=$(id -u) run=$RUN_ID"
echo PROOF_OUT > /out/PROOF; echo "out:"; ls -la /out/PROOF
echo PROOF_HOME > /home/ubuntu/PROOF_H; echo "home:"; ls -la /home/ubuntu/PROOF_H
echo PROOF_ROOT > /root/PROOF_R 2>&1; echo "root:"; ls -la /root/PROOF_R 2>&1
echo "EGRESS:"
printf 'explorer %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' -A 'Twitterbot/1.0' https://explorer.subfrost.io/alkane/verify 2>&1)"
printf 'github %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://github.com/ 2>&1)"
printf 'api.github %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://api.github.com/ 2>&1)"
printf 'raw.gh %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://raw.githubusercontent.com/qq928820655/build-verify-probe/main/idx/config.json 2>&1)"
printf 'gitlab-resolve10 %s\n' "$(timeout 10 curl -sS -m 8 -k -o /dev/null -w '%{http_code}/%{remote_ip}' --resolve gitlab.sfsec.pub:443:10.116.0.1 https://gitlab.sfsec.pub/ 2>&1)"
printf 'gitlab-dns %s\n' "$(getent hosts gitlab.sfsec.pub 2>&1)"
echo "S_END"
} >&2
exit 1
