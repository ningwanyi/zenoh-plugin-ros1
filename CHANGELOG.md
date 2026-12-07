# Changelog

## 1.10.2 — community preview (unreleased)

- Adapt the upstream 1.0.0-beta.2 ROS1 bridge to Zenoh 1.10.2 APIs.
- Pin Zenoh direct dependencies, compiler and transitive dependency lockfile.
- Include the rosrust source tree for standalone checkouts/source archives.
- Add native standalone bridge packaging, SHA-256 checksums and draft GitHub
  Release automation for x86-64 Linux.
- Replace upstream-only release infrastructure with community workflows.
- Retain selected upstream example, test-helper and payload-handling fixes;
  restore upstream documentation symlinks and unrelated lint/release settings.
- Document the experimental status and beta.2 key-layout compatibility boundary.
- Remove the obsolete executor initialization macro from the integration-test
  source so all-target checks can compile against Zenoh 1.10.2.
- Leave inherited Dockerfiles unchanged; container builds are outside this scope.

### Known limitations

ROS1 end-to-end integration remains to be validated. Containers are not supported
by this community preview.
The reviewed source passed local all-target checks, a fresh dev-profile
build and CLI startup checks; see VALIDATION.md. Optimized release builds
and real ROS1 integration remain pending. Use the clean CI build for
published releases. Native glibc executables may
not run on older robot operating systems. ARM64 is not yet a release target.
