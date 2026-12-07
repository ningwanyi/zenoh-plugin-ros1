# ROS1 bridge for Zenoh 1.10.2 — community adaptation

**Status: experimental — ROS1 integration testing pending.**

This is an unofficial community fork of
[eclipse-zenoh/zenoh-plugin-ros1](https://github.com/eclipse-zenoh/zenoh-plugin-ros1),
maintained in [ningwanyi/zenoh-plugin-ros1](https://github.com/ningwanyi/zenoh-plugin-ros1).
It adapts the beta.2-based ROS1 bridge to a fixed Zenoh **1.10.2** dependency
set. It is not an Eclipse Foundation release and is not endorsed or
maintained by the upstream Eclipse Zenoh team.

This branch is a development preview, not a production-ready release.
Upstream binaries, Debian packages and official container images are not
distribution artifacts of this fork.

## Scope

- Exact Zenoh 1.10.2 direct dependency constraints and a committed lockfile.
- A pinned Rust compiler and vendored rosrust sources.
- API compatibility changes for the standalone ROS1 bridge.
- Native Linux packaging with license files and SHA-256 checksums.
- Community build checks and optional draft-prerelease automation.

The bridge forwards serialized ROS1 messages. It does not provide an
application-specific JSON schema or automatic custom-message decoding.

## Compatibility with upstream

The maintenance branch is based on the beta.2 source distribution, with
selected upstream fixes retained. It does **not** incorporate every feature
from the current upstream default branch.

In particular, this preview retains the beta.2 key layout:

```text
<hex(datatype)>/<md5>/<topic-without-leading-slash>
```

The later upstream bridge-namespace key segment and `--bridge_namespace`
option are not included. Do not assume wire-level compatibility with
bridges configured to use the later namespaced layout.

## Validation status

The earlier local migration produced an executable reporting 1.10.2 and
recorded a successful session with a Zenoh 1.10.2 router. Those checks did
not include a running ROS master and do not establish end-to-end correctness.

For this maintenance branch:

- Linux x86-64 offline dependency resolution has been checked.
- Build validation and its limitations are recorded in `VALIDATION.md`.
- Real ROS1 discovery, bidirectional topics, services, custom messages and
  reconnect behavior still require integration testing.
- Robot operating-system and glibc compatibility remain to be verified.

Dependency locking improves repeatability; bit-for-bit reproducible builds
and production reliability are not claimed.

## Build from source

Use the `community/zenoh-1.10.2` branch. Install Rust/rustup, a C/C++ compiler,
CMake and pkg-config. `rust-toolchain.toml` selects the pinned compiler.
The rosrust sources are included; no submodule initialization is required.

```sh
git clone --branch community/zenoh-1.10.2 https://github.com/ningwanyi/zenoh-plugin-ros1.git
cd zenoh-plugin-ros1
cargo build --locked --release -p zenoh-bridge-ros1
./target/release/zenoh-bridge-ros1 --version
```

The branch becomes available remotely only after the maintainer pushes it.

## Run the native bridge

Start your ROS master and configure the ROS network first. The bridge must
reach both the master and the TCPROS addresses advertised by ROS nodes.

```sh
export ROS_MASTER_URI=http://127.0.0.1:11311
./target/release/zenoh-bridge-ros1 \
  -m client -e tcp/ROUTER_IP:7447 --no-multicast-scouting
```

Replace `ROUTER_IP` with your router's address. Set `ROS_IP` or `ROS_HOSTNAME`
when required. Do not expose an unauthenticated router to the public Internet.

Prefer the standalone executable. Loading a separately compiled dynamic
plugin into a router requires compatible Rust ABI and build features;
matching version strings alone is insufficient.

## Native packaging

```sh
sh scripts/package.sh
(cd dist && sha256sum -c *.sha256)
```

The default packaging target is Linux x86-64. Artifacts are written to
`dist/` and are not committed. The script does not publish anything.
ARM64 is not currently part of the release validation matrix.

Docker configuration and container publication are out of scope. Inherited
upstream Dockerfiles are unchanged and are not validated for this preview.

## Documentation

- `MIGRATION-1.10.2.md`: migration details and compatibility boundaries.
- `FORK.md`: source provenance and community maintenance scope.
- `VALIDATION.md`: checks performed and remaining verification work.
- `PUBLISH.md`: review, commit, tag and draft-release procedure.
- `CHANGELOG.md`: community changes and known limitations.

No stable release is claimed. Run build checks and real ROS1 integration
tests before considering any production deployment or stable release tag.

## License and attribution

The original project and this adaptation use **EPL-2.0 OR Apache-2.0**.
See `LICENSE`, `NOTICE.md` and the source copyright headers. Vendored
dependencies retain their own licenses, including `rosrust/LICENSE`.

Eclipse and Zenoh names and logos are trademarks of their respective
owners. This fork does not imply official affiliation or endorsement.
