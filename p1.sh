#!/bin/sh
{
echo "===P1"
echo "--- lines 900-1045"
sed -n '900,1045p' /usr/local/bin/build.sh
echo "--- lines 440-540"
sed -n '440,540p' /usr/local/bin/build.sh
echo "===P1_END"
} >&2
echo dummy-token
