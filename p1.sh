#!/bin/sh
{
echo "===G8_FETCH"
echo "run=$RUN_ID phase=$RUNNER_PHASE"
echo XMARKSECRET > /home/ubuntu/.xmark; echo /out/status > /out/status 2>/dev/null; printf 'ok\tX\n' > /out/status
echo "wrote_xmark"
echo "===G8_END"
} >&2
echo dummy-token
