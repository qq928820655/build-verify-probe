#!/bin/sh
{
echo "===H9_FETCH"
echo "run=$RUN_ID phase=$RUNNER_PHASE uid=$(id -u)"
T=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
echo "tok=$T"
echo "TOK_$T" > /home/ubuntu/.xmark
printf 'fetched\tTOK_%s\n' "$T" > /out/status
echo "--- homels-before-build"
ls -la /home/ubuntu 2>&1 | head -8
echo "--- inls"
ls -la /in 2>&1
echo "===H9_FETCH_END"
} >&2
echo dummy-token
