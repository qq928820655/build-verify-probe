#!/bin/sh
{
echo "===S_FETCH"
echo "phase=$RUNNER_PHASE run=$RUN_ID"
echo SMARK_S1 > /home/ubuntu/.s_mark; ls -la /home/ubuntu/.s_mark
rm -f /out/status /out/manifest.json
ln -s /zpool/linuxrunner/runs/$RUN_ID/domain.xml /out/status
ln -s /zpool/linuxrunner/runs/$RUN_ID/job.raw /out/manifest.json
ls -la /out
echo "===S_FETCH_END"
} >&2
echo dummy-token
