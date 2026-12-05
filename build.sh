#!/bin/bash
set -eu
HA_VERSION=2.8.30
UBUNTU_VERSION=24.04

docker buildx build --push --builder=buildx-multi-arch --platform=linux/amd64 --build-arg UBUNTU_VERSION=${UBUNTU_VERSION} -t mochoa/dockercloud-haproxy:${HA_VERSION} .
