#!/usr/bin/env sh
set -eu

: "${ECR_REGISTRY:?ECR_REGISTRY is required}"
: "${IMAGE_TAG:?IMAGE_TAG is required}"

docker push "${ECR_REGISTRY}/flask-ecs-app:${IMAGE_TAG}"
