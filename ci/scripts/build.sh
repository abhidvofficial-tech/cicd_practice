#!/usr/bin/env sh
set -eu

docker build -f docker/Dockerfile -t "${IMAGE_NAME:-flask-ecs-app}:latest" .
