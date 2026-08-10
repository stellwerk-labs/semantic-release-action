#!/bin/sh
set -eu

repository_root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
. "$repository_root/action/outputs.sh"

temporary_directory=$(mktemp -d)
trap 'rm -rf "$temporary_directory"' EXIT HUP INT TERM
test_count=0

fail() {
    printf 'not ok %s - %s\n' "$test_count" "$1" >&2
    exit 1
}

pass() {
    printf 'ok %s - %s\n' "$test_count" "$1"
}

new_repository() {
    repository=$1
    mkdir "$repository"
    git -C "$repository" init -q
    git -C "$repository" config user.name test
    git -C "$repository" config user.email test@example.com
    printf 'fixture\n' > "$repository/fixture"
    git -C "$repository" add fixture
    git -C "$repository" commit -q -m 'test: create fixture'
}

assert_equal() {
    expected=$1
    actual=$2
    description=$3
    test_count=$((test_count + 1))
    [ "$actual" = "$expected" ] || fail "$description: expected <$expected>, got <$actual>"
    pass "$description"
}

root_and_module_tags="$temporary_directory/root-and-module-tags"
new_repository "$root_and_module_tags"
git -C "$root_and_module_tags" tag v2.0.0
git -C "$root_and_module_tags" tag shared/v2.0.0
version=$(cd "$root_and_module_tags" && release_version_at_head)
assert_equal v2.0.0 "$version" 'module tag is ignored beside a root release tag'

unprefixed_tag="$temporary_directory/unprefixed-tag"
new_repository "$unprefixed_tag"
git -C "$unprefixed_tag" tag 2.1.3
version=$(cd "$unprefixed_tag" && release_version_at_head)
assert_equal 2.1.3 "$version" 'unprefixed stable semantic version is accepted'

module_tag_only="$temporary_directory/module-tag-only"
new_repository "$module_tag_only"
git -C "$module_tag_only" tag shared/v2.0.0
version=$(cd "$module_tag_only" && release_version_at_head)
assert_equal '' "$version" 'module-only tag is not reported as a root release'

ambiguous_tags="$temporary_directory/ambiguous-tags"
new_repository "$ambiguous_tags"
git -C "$ambiguous_tags" tag 2.0.0
git -C "$ambiguous_tags" tag v2.0.0
test_count=$((test_count + 1))
if (cd "$ambiguous_tags" && release_version_at_head >/dev/null 2>&1); then
    fail 'multiple root release tags must be rejected'
fi
pass 'multiple root release tags are rejected'

GITHUB_OUTPUT="$temporary_directory/github-output"
export GITHUB_OUTPUT
: > "$GITHUB_OUTPUT"
write_github_output version v2.0.0
output=$(cat "$GITHUB_OUTPUT")
assert_equal 'version=v2.0.0' "$output" 'valid single-line output is written once'

: > "$GITHUB_OUTPUT"
injected_value=$(printf 'v2.0.0\nstable_release=true')
test_count=$((test_count + 1))
if write_github_output version "$injected_value" >/dev/null 2>&1; then
    fail 'multiline output must be rejected'
fi
[ ! -s "$GITHUB_OUTPUT" ] || fail 'multiline output must not write partial data'
pass 'multiline output is rejected without modifying GITHUB_OUTPUT'

printf '1..%s\n' "$test_count"
