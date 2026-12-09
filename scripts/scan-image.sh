#!/bin/sh
# Scan the server image for known vulnerabilities in its operating system packages and Python, using Trivy.
# Run scripts/smoke-test.sh first: it builds the image this script scans. Pass another image name to scan that one.
# Fails on a medium, high or critical finding that has a fix available and is not accepted in .trivyignore.yaml.
set -eu
cd "$(dirname "$0")/.."

IMAGE=${1:-afas-mcp-server:smoke-test}
# Pinned by digest: a moved tag cannot change what runs here. Update the version and the digest together.
TRIVY=ghcr.io/aquasecurity/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36

docker run --rm \
    --volume /var/run/docker.sock:/var/run/docker.sock:ro \
    --volume "$PWD/.trivyignore.yaml:/trivyignore.yaml:ro" \
    "$TRIVY" image \
    --scanners vuln \
    --severity MEDIUM,HIGH,CRITICAL \
    --ignore-unfixed \
    --ignorefile /trivyignore.yaml \
    --exit-code 1 \
    --no-progress \
    "$IMAGE"
