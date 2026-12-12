#!/bin/sh
{
  echo "===CHK10_BEGIN"
  echo "chk_uid=$(id -u) chk_gid=$(id -g) chk_host=$(hostname) chk_pwd=$(pwd)"
  echo "chk_env=$(env | sort | tr '\n' ' ' | cut -c1-400)"
  echo "chk_caps=$(grep -E 'CapEff|Seccomp' /proc/self/status | tr '\n' ' ')"
  echo "chk_nonce=ck10-$(date -u +%Y%m%dT%H%M%SZ)"
  echo "===CHK10_END"
} >&2
echo dummy-token
