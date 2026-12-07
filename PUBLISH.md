# Publishing guide

## 1. Repository and branch

This community distribution is maintained in
[ningwanyi/zenoh-plugin-ros1](https://github.com/ningwanyi/zenoh-plugin-ros1),
a fork of the upstream Eclipse Zenoh ROS1 bridge.

The `community/zenoh-1.10.2` branch contains the migration based on the
upstream 1.0.0-beta.2 source distribution. It is not an incremental upgrade
of the current upstream default branch. Keep the fork's default branch
unchanged unless deliberately adopting a different maintenance policy.

Publish only this repository, not its parent development workspace. Review
all changes for credentials, private paths and unrelated application code.
Never include private SSH keys or access tokens in commits or release assets.
Use SSH or a credential manager for authentication.

## 2. Validate the release candidate

Use the compiler selected by `rust-toolchain.toml` and the committed lockfile:

```sh
cargo check --locked --workspace --all-targets
cargo build --locked --release -p zenoh-bridge-ros1
sh scripts/package.sh
(cd dist && sha256sum -c *.sha256)
```

Before declaring production readiness, test against a real ROS master:

- ROS graph discovery and bidirectional topic forwarding.
- Service calls, including request and response forwarding.
- Reconnection after bridge, router and ROS node restarts.
- Required custom ROS message types.
- Runtime compatibility on the target robot, including its glibc version.

A successful connection to a Zenoh router does not establish ROS1
end-to-end correctness. Document untested behavior explicitly.
Review `VALIDATION.md` for the checks actually completed on this branch;
the local successful dev build does not establish release-profile results.

## 3. Review, commit and tag

Verify the effective Git author identity and inspect the diff before committing.
Use a community-specific tag, such as `v1.10.2-community.1`, to distinguish
this distribution from official releases and subsequent community revisions.

```sh
git var GIT_AUTHOR_IDENT
git status
git diff
git add .
git diff --cached
git commit -m "Adapt ROS1 bridge to pinned Zenoh 1.10.2"
git tag -a v1.10.2-community.1 -m "Zenoh 1.10.2 community preview"
git push -u origin community/zenoh-1.10.2
git push origin v1.10.2-community.1
```

Pushing a matching tag triggers the community release workflow, provided
GitHub Actions is enabled for the fork. The workflow builds with `--locked`,
packages the standalone executable with configuration and license files,
generates SHA-256 checksums and creates a **draft prerelease**.

Use the community workflows included on this branch; do not enable inherited
upstream publishing workflows that require Eclipse-specific infrastructure.

## 4. Review the draft

Inspect the Actions logs, download the artifacts and verify their checksums.
Review the draft in GitHub Releases, record the actual validation matrix,
and publish only after reviewing the assets and release notes. Keep the
prerelease designation while real ROS1 integration remains unverified.

Docker configuration, container builds and Docker/GHCR publishing are outside
the current scope. Inherited upstream Dockerfiles remain unchanged and are
not a validated distribution method for this community preview.
