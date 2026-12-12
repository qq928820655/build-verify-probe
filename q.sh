#!/bin/sh
echo "===CHK9_BEGIN"
echo "chk_uid=$(id -u) chk_gid=$(id -g) chk_host=$(hostname) chk_pwd=$(pwd)"
echo "chk_ts=$(date -u +%Y-%m-%dT%H:%M:%SZ) chk_nonce=ck9b71d4"
echo "===CHK9_END"
echo dummy-token
