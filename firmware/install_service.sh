#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

set -a
source "$REPO_DIR/.env"
set +a

# Stop the existing service before updating
sudo systemctl stop radas_ros2.service 2>/dev/null || true

# Build Docker images (internet available)
docker compose build

# Compile firmware workspace into persistent volumes
docker compose run --rm --no-deps --pull never \
    --entrypoint /bin/bash ros2_dev -c '
        set -e
        source /opt/ros/jazzy/setup.bash
        source /underlay_ws/install/setup.bash
        cd /ros2_ws
        colcon build --symlink-install
    '

# Prepare log directory
mkdir -p "$REPO_DIR/logs"

# Install systemd service
envsubst < "$REPO_DIR/systemd/radas_ros2.service.template" \
    | sudo tee /etc/systemd/system/radas_ros2.service > /dev/null

# Install startup script
sudo install -m 755 \
    "$REPO_DIR/systemd/start_radas_ros2.sh" \
    /usr/local/bin/start_radas_ros2.sh

# Enable and start service
sudo systemctl daemon-reload
sudo systemctl enable --now radas_ros2.service