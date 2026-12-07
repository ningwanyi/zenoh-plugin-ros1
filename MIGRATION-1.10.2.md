# Migrating the ROS1 bridge to Zenoh 1.10.2

## Purpose and provenance

This community adaptation ports the upstream `zenoh-plugin-ros1`
1.0.0-beta.2 source distribution to the Zenoh 1.10.2 APIs. It provides a
version-locked standalone ROS1 bridge for deployments using a Zenoh 1.10.2
router. It is not an official Eclipse Foundation release.

The repository preserves the fork's upstream Git history. The maintenance
branch contains a migrated beta.2-based source snapshot with selected upstream
fixes retained, not a claim that all changes on the current upstream default
branch have been incorporated.

## Dependency and toolchain changes

| Component | Change |
| --- | --- |
| Workspace packages | Community package version set to 1.10.2 |
| Zenoh core, configuration, REST plugin and plugin trait | Direct dependencies pinned to exactly 1.10.2 |
| Rust compiler | Pinned to 1.100.1, matching the previously used local compiler |
| Transitive dependencies | Preserved in the committed Cargo.lock |
| traitobject | Locked to 0.1.1 to avoid conflicting implementations encountered with 0.1.0 |
| rosrust | Vendored source from the ZettaScaleLabs fork; no submodule initialization required |

The recorded rosrust revision is
`c9e48ca5be3ebca2fffb7b52dbef4e339512e138`. Its license and upstream
source notices are preserved. The old compiler pinned by the beta.2
distribution could not parse dependencies using edition 2024.

## Zenoh API adaptations

| Area | Adaptation |
| --- | --- |
| Reliability | Import from the QoS module instead of the former pubsub location |
| Payload extraction | Use `payload().to_bytes().to_vec()` for byte payloads |
| Subscriber and query handlers | Use `FifoChannelHandler` instead of assuming a raw flume receiver |
| Plugin runtime | Use `DynamicRuntime` for plugin startup and runtime handling |
| Plugin configuration | Retrieve plugin configuration through the updated runtime configuration API |
| Explicit Zenoh ID | Pass an optional Zenoh ID to the updated setter |
| Test helpers | Import `ModeDependentValue` from zenoh-config and update configuration and byte-handling APIs |

Test-helper changes are also relevant to normal compilation because the
plugin's default features include test-related code.

## Build

Install the pinned Rust toolchain, a C/C++ compiler, CMake and pkg-config.
Run from the repository root:

```sh
cargo build --locked --release -p zenoh-bridge-ros1
```

The executable is written to `target/release/zenoh-bridge-ros1`.
To build a release archive and its SHA-256 checksum:

```sh
sh scripts/package.sh
```

The packaging script uses an explicit Linux target, so its build output
is under `target/x86_64-unknown-linux-gnu/release` by default.
See `PUBLISH.md` for release review and tagging instructions.

Dependency locking and a pinned compiler improve repeatability; they do
not establish bit-for-bit reproducibility across operating systems or
linker environments.

## Native deployment

Run the standalone bridge on a host that can reach the ROS master and
all advertised ROS node endpoints:

```sh
export ROS_MASTER_URI=http://127.0.0.1:11311
./target/release/zenoh-bridge-ros1 \
  -m client -e tcp/ROUTER_IP:7447 --no-multicast-scouting
```

Replace `ROUTER_IP` with the actual router address. Configure `ROS_IP` or
`ROS_HOSTNAME` as required by the ROS network. Do not expose an
unauthenticated router directly to the Internet.

Prefer the standalone executable to a separately loaded dynamic plugin.
Matching visible version strings alone does not guarantee compatible
Rust plugin ABI or matching build features. A dynamically loaded plugin
requires a compatible router build and separate validation.

Docker setup and image publication are not part of this migration scope.

## Validation and known limitations

The original local migration notes recorded:

- Successful compilation of the standalone bridge and ROS1 dynamic library.
- A standalone executable reporting version 1.10.2.
- Successful initialization of the embedded ROS1 plugin and establishment
  of a Zenoh session with a 1.10.2 router.

No ROS master was available during those checks. ROS graph polling errors
were observed, and **ROS1 end-to-end forwarding was not verified**.
Providing a working ROS master addresses that missing prerequisite but
does not establish that every remaining error will disappear.

After copying the source into this fork, Linux x86-64 offline dependency
resolution with the committed lockfile was checked successfully. See
VALIDATION.md for subsequent build checks and their actual results.

Before a production release, validate discovery, topic forwarding in both
directions, services, reconnect behavior, custom messages and the target
robot's runtime compatibility. Release automation initially creates draft
prereleases rather than claiming production readiness.

## Application compatibility

The bridge uses ROS1 serialized binary payloads and its existing key mapping
based on the ROS datatype, message MD5 and topic name. It does not convert
messages to application-specific JSON structures. Consumers must match
the bridge's key format and decode the appropriate ROS1 message types.
Application-specific decoders and command semantics are outside this port.

This preview intentionally retains the beta.2 key layout without the later
upstream bridge-namespace segment. The upstream namespace option is not
included. Consumers expecting the newer namespaced format need separate
compatibility work; this is not an interchangeable replacement for every
upstream configuration.
