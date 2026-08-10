#!/bin/sh

release_version_at_head() {
    release_tags=$(
        git tag --points-at HEAD |
            LC_ALL=C grep -E '^(v)?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' || true
    )
    release_tag_count=$(printf '%s\n' "$release_tags" | awk 'NF { count++ } END { print count + 0 }')

    if [ "$release_tag_count" -gt 1 ]; then
        printf 'multiple release version tags point at HEAD:\n%s\n' "$release_tags" >&2
        return 1
    fi

    printf '%s' "$release_tags"
}

write_github_output() {
    output_name=$1
    output_value=$2

    case "$output_name" in
    branch | build_time | version | target_environment | stable_release) ;;
    *)
        printf 'unsupported GitHub output name: %s\n' "$output_name" >&2
        return 1
        ;;
    esac

    single_line_value=$(printf '%s' "$output_value" | tr -d '\r\n')
    if [ "$single_line_value" != "$output_value" ]; then
        printf 'refusing to write multiline GitHub output: %s\n' "$output_name" >&2
        return 1
    fi

    printf '%s=%s\n' "$output_name" "$output_value" >> "$GITHUB_OUTPUT"
}
