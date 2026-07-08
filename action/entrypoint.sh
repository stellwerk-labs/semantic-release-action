#!/bin/sh -l
set -eu

token="$1"
if [ -z "$token" ]; then
    echo "No token provided"
    exit 1
fi

export GITHUB_TOKEN="$token"

branch=${GITHUB_REF##*/}
echo "Branch: ${branch}"
echo "branch=${branch}" >> "$GITHUB_OUTPUT"
build_time=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "Build time: ${build_time}"
echo "build_time=${build_time}" >> "$GITHUB_OUTPUT"

## Perform the release
git config --global --add safe.directory /github/workspace

release_conf=.releaserc.json
if [ ! -f "$release_conf" ]; then
    echo "$release_conf does not exist, using default."
    cp "/action/default${release_conf}" $release_conf
fi

/action/node_modules/.bin/semantic-release

## Expose the version as output, default to the current tag, use git sha otherwise
version=$(git tag --points-at HEAD)
environment="development"
stable_release=true

if [ "${version}" = "" ]; then
    stable_release=false
    commit_message=$(git log -1 --pretty=%B)
    case "$commit_message" in
    # Parse [deploy] from commit message
    *"[deploy]"*)
        version=$(git rev-parse HEAD)
        environment="development"
        ;;
    # Parse [deploy:environment] from commit message
    *"[deploy:"*)
        version=$(git rev-parse HEAD)
        # Inspired by https://stackoverflow.com/a/11568930
        environment=$(echo "$commit_message" |  sed -n "s/^.*deploy:\s*\([0-9A-Za-z-]*\).*$/\1/p")
    esac
fi

echo "Version: ${version}"
echo "version=${version}" >> "$GITHUB_OUTPUT"

echo "Target environment: ${environment}"
echo "target_environment=${environment}" >> "$GITHUB_OUTPUT"

echo "Stable release: ${stable_release}"
echo "stable_release=${stable_release}" >> "$GITHUB_OUTPUT"
