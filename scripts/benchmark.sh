#!/bin/bash
# Run entry of the tun2socks benchmarks (Ubuntu 26.04).
#
# Usage:
#   scripts/benchmark.sh all                 # fetch, build, run, update Benchmarks.md and charts
#   scripts/benchmark.sh fetch               # clone/build mainline + download latest releases
#   scripts/benchmark.sh run [--only a,b]    # run benchmarks, merge into res/benchmarks.json
#   scripts/benchmark.sh run --loops 3       # run each test 3 times, keep the highest throughput
#   scripts/benchmark.sh md                  # regenerate Benchmarks.md
#   scripts/benchmark.sh chart               # regenerate res/*.png
#   scripts/benchmark.sh clean               # remove leftover netns
#
# Options are passed to benchmark.py, see: scripts/benchmark.py --help

set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
SUDO=
[ "$(id -u)" -ne 0 ] && SUDO="sudo --preserve-env=GITHUB_TOKEN,BENCH_WORK"

PKGS="git build-essential iproute2 iperf3 python3 python3-matplotlib fonts-liberation"
missing=
for p in $PKGS; do
	dpkg -s "$p" >/dev/null 2>&1 || missing="$missing $p"
done
if [ -n "$missing" ]; then
	echo "==> installing:$missing"
	$SUDO apt-get update
	$SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $missing
fi

exec $SUDO python3 "$DIR/benchmark.py" "$@"
