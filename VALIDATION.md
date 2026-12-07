# Validation status

This branch is experimental. No production-readiness claim is made.

## Completed checks

- Linux x86-64 dependency resolution with the committed lockfile, offline.
- Exact 1.10.2 versions for the relevant Zenoh packages in the resolved graph.
- Shell syntax of the native packaging script.
- Preservation of upstream license files and rosrust license.
- Patch whitespace checks against the fork's default branch.
- Restoration of the plugin README symlink and unrelated upstream settings.
- Text-file scan for Chinese text, development-machine absolute paths and
  private-key headers, excluding Git metadata and build output. This is not
  a comprehensive secret audit.

## Build verification

Verified locally on Linux x86-64 with Rust 1.100.1 during the pre-push
review on 2026-12-07:

| Check | Result |
| --- | --- |
| `cargo check --locked --offline --workspace --all-targets -j 8` | Passed |
| `cargo build --locked --offline -p zenoh-bridge-ros1 -j 8` | Passed, dev profile |
| `target/debug/zenoh-bridge-ros1 --version` | Passed |
| `target/debug/zenoh-bridge-ros1 --help` | Passed |
| `sh -n scripts/package.sh` | Passed, syntax only |

These commands used the installed stable toolchain, whose reported compiler
version matched the pinned version exactly. They built this repository's
source in its own target directory, not an executable copied from the
earlier migration workspace.

The first compilation attempt failed because the system temporary filesystem
was full. Retrying with a project-local temporary directory resolved this
environmental issue without deleting system files:

```sh
mkdir -p target/tmp
export TMPDIR="$PWD/target/tmp"
```

The all-target check also exposed an obsolete executor-initialization macro
in integration-test source. That invocation was removed, and the subsequent
all-target check passed. Integration-test binaries were not executed.

The inherited version macros report Git-derived identifiers in a Git
checkout. The tested uncommitted tree reported `v2b1cfac-modified`; this is
a source identifier, not the resolved Zenoh dependency version. Dependency
resolution separately confirmed Zenoh 1.10.2. Future commits or tags change
the Git-derived version output.

Warnings remain in project/dependency code, including deprecated APIs,
unused items and future-incompatibility notices for bitflags 0.7.0,
buf_redux 0.8.4 and multipart 0.18.0. Warnings were not treated as errors
or suppressed. Passing these checks does not establish runtime correctness.

## Not verified

- End-to-end ROS1 topic forwarding in both directions.
- ROS1 service request/response forwarding.
- Discovery, reconnect behavior and custom message compatibility with real nodes.
- Runtime compatibility on the target robot, including glibc requirements.
- ARM64 compilation and execution.
- Native release archive installation on a clean target host.
- Optimized release-profile compilation of this reviewed source tree.
- Execution of integration tests; the all-target check only compiled/checked
  their source.

Docker builds and container publishing are outside the current scope.

## Earlier local migration evidence

The earlier local migration notes recorded compilation of the bridge and
dynamic library, a version report of 1.10.2 and a Zenoh session established
with a 1.10.2 router. No ROS master was available for those checks. These
observations do not substitute for a fresh build of this branch or for
real ROS1 integration tests.
