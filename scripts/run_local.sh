#!/usr/bin/env sh
set -eu

python3 -m flask --app app.app run --host=0.0.0.0 --port=8080 --debug
