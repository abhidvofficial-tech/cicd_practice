#!/usr/bin/env sh
set -eu

: "${CLUSTER_NAME:?CLUSTER_NAME is required}"
: "${SERVICE_NAME:?SERVICE_NAME is required}"

aws ecs wait services-stable --cluster "$CLUSTER_NAME" --services "$SERVICE_NAME"
