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

1. Add your repository under [Manage Actions access](https://github.com/orgs/stellwerk-labs/packages/container/semantic-release-action/settings)

To validate whether your commits are formatted as required, you can use the following action:

```yaml
lint-commits:
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v3
      with:
        fetch-depth: 0
    - run: |
        echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u $ --password-stdin
        docker run --pull=always --rm --entrypoint cat \
          ghcr.io/stellwerk-labs/semantic-release-action /action/default.commitlint.config.mjs > commitlint.config.mjs
    - uses: wagoid/commitlint-github-action@v6
```
