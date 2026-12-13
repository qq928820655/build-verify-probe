#!/bin/sh
{
echo "===F_INTERNAL_VIEW"
printf 'myip: '; timeout 8 curl -sS -m 6 https://api.ipify.org 2>&1; echo
printf 'explorer_root %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' -A 'Twitterbot/1.0' https://explorer.subfrost.io/ 2>&1)"
printf 'explorer_verifypage %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' -A 'Twitterbot/1.0' https://explorer.subfrost.io/alkane/verify 2>&1)"
printf 'explorer_api_key %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}' -A 'Twitterbot/1.0' -H 'X-Subfrost-Api-Key: 5d37098b75581792a44b9d230d48aa75' https://explorer.subfrost.io/api/alkane/verify/run?run_id=00000000-0000-0000-0000-000000000000 2>&1)"
printf 'explorer_api_nokey %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}' -A 'Twitterbot/1.0' https://explorer.subfrost.io/api/alkane/verify/run?run_id=00000000-0000-0000-0000-000000000000 2>&1)"
printf 'internal-api %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://internal-api.subfrost.io/ 2>&1)"
printf 'api.subfrost %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://api.subfrost.io/ 2>&1)"
printf 'cdn_health %s\n' "$(timeout 10 curl -sS -m 8 -o /dev/null -w '%{http_code}/%{remote_ip}' https://cdn.subfrost.io/health 2>&1)"
printf 'probe_443_1.1.1.1 '; timeout 5 curl -sS -m 4 -o /dev/null -w '%{http_code}\n' https://1.1.1.1/ 2>&1
echo "===F_END"
} >&2
exit 1
