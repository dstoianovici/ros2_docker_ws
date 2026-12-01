#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Use Compose's resolved bind path so .env and shell overrides match the container.
workspace=$(docker compose config --format json ros2 | python3 -c '
import json
import sys

volumes = json.load(sys.stdin)["services"]["ros2"]["volumes"]
for volume in volumes:
    if volume["type"] == "bind" and volume["target"] == "/ws":
        print(volume["source"])
        break
else:
    sys.exit("The ros2 service has no workspace bind mount at /ws.")
')

cd -P -- "$workspace"
if [[ $PWD == / ]]; then
  echo "Refusing to clean the filesystem root." >&2
  exit 1
fi
rm -rf -- build install log
