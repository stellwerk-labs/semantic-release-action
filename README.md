# semantic-release-action

Wrapper around <https://semantic-release.gitbook.io/semantic-release/>.

## Inputs

### `token`

GitHub token to be used

## Outputs

### `branch`

Current branch name

### `build_time`

Current build time string

### `version`

Released root semantic version. Tags scoped to a subdirectory or module, such
as `shared/v2.0.0`, are ignored. If more than one root semantic-version tag
points at the release commit, the action fails instead of returning an
ambiguous or multiline output.

### `target_environment`

Target environment for the release

### `stable_release`

Is the version a stable release or a release candidate.

## Usage

1. Copy the snipped below without any changes.
The docker image is intentionally not pinned to simplify rolling out config changes.

```yaml
- id: release
  uses: stellwerk-labs/semantic-release-action@main
  with:
    token: ${{ secrets.GITHUB_TOKEN }}
```

## With commitlint

Use the official Commitlint image with a repository-owned `commitlint.config.mjs`.
This example checks the full commit range for a pull request.

```yaml
lint-commits:
  if: github.event_name == 'pull_request'
  runs-on: ubuntu-latest
  permissions:
    contents: read
  steps:
    - uses: actions/checkout@v6
      with:
        fetch-depth: 0
        persist-credentials: false
    - name: Lint commit messages
      env:
        COMMIT_BASE: ${{ github.event.pull_request.base.sha }}
        COMMIT_HEAD: ${{ github.event.pull_request.head.sha }}
      run: |
        docker run --rm --network none --read-only --cap-drop ALL \
          --security-opt no-new-privileges --user "$(id -u):$(id -g)" \
          --mount "type=bind,source=$PWD/.git,target=/checkout,readonly" \
          --mount "type=bind,source=$PWD/commitlint.config.mjs,target=/config/commitlint.config.mjs,readonly" \
          --workdir /checkout \
          docker.io/commitlint/commitlint:21.3.0@sha256:62fd292ea9765218ae76b2db37d61d58b97ed11f1e15bc75d5419376e051ac5a \
          --config /config/commitlint.config.mjs --from "$COMMIT_BASE" --to "$COMMIT_HEAD"
```

See [this repository's CI](.github/workflows/ci.yml) for push events and
[the default configuration](action/default.commitlint.config.mjs) for an example policy.
