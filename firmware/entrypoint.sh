#!/bin/bash
set -e

source /opt/ros/jazzy/setup.bash
source /underlay_ws/install/setup.bash

cd /ros2_ws
source /ros2_ws/install/setup.bash

wait_for_lidar() {
    local name="$1"
    local ip="$2"

    echo "Waiting for $name at $ip..."

    until ping -c 1 -W 1 "$ip" >/dev/null 2>&1; do
        sleep 2
    done

    echo "$name is reachable."
}

wait_for_lidar "XT32" "$XT32_IP"
wait_for_lidar "JT128" "$JT128_IP"

exec "$@"