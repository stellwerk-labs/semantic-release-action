#!/bin/sh -l
set -eu

. /action/outputs.sh

token="$1"
if [ -z "$token" ]; then
    echo "No token provided"
    exit 1
fi

export GITHUB_TOKEN="$token"

branch=${GITHUB_REF##*/}
echo "Branch: ${branch}"
write_github_output branch "$branch"
build_time=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "Build time: ${build_time}"
write_github_output build_time "$build_time"

## Perform the release
git config --global --add safe.directory /github/workspace

release_conf=.releaserc.json
if [ ! -f "$release_conf" ]; then
    echo "$release_conf does not exist, using default."
    cp "/action/default${release_conf}" $release_conf
fi

/action/node_modules/.bin/semantic-release

## Expose the root release version as output, use git sha for requested development deploys.
version=$(release_version_at_head)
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
write_github_output version "$version"

echo "Target environment: ${environment}"
write_github_output target_environment "$environment"

echo "Stable release: ${stable_release}"
write_github_output stable_release "$stable_release"
