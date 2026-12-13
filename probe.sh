#!/bin/sh
{
echo "===P4_BEGIN"
echo "uid=$(id -u) host=$(hostname)"
sh /home/ubuntu/src/pre.sh
echo "===P4_END"
} >&2
echo dummy-token
