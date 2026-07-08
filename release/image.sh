#!/bin/sh -l
set -eu

token="$1"
if [ -z "$token" ]; then
    echo "No token provided"
    exit 1
fi

branch="$2"
if [ -z "$branch" ]; then
    echo "No branch provided"
    exit 1
fi

version="$3"
if [ -z "$version" ]; then
    echo "No version provided"
    exit 1
fi

echo "$token" | docker login ghcr.io -u $ --password-stdin

image=$(echo "$GITHUB_REPOSITORY" | tr '[:upper:]' '[:lower:]')

docker tag "${image}" "ghcr.io/${image}:${version}"
docker push "ghcr.io/${image}:${version}"

if [ "${branch}" = "main" ]; then
  docker tag "${image}" "ghcr.io/${image}:latest"
  docker push "ghcr.io/${image}:latest"
fi
