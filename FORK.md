# Community distribution: Zenoh ROS1 bridge 1.10.2

This is an unofficial community adaptation of
https://github.com/eclipse-zenoh/zenoh-plugin-ros1, based on the
1.0.0-beta.2 source distribution. It is not an Eclipse Foundation release
and is not endorsed by the upstream maintainers.

## Scope and provenance

- Zenoh core, REST plugin and plugin-trait dependencies are pinned to exactly
  1.10.2; the committed Cargo.lock locks transitive dependencies.
- Rust is pinned to 1.100.1, the locally verified compiler. A compiler bump
  requires a fresh build and validation. Bit-for-bit reproducibility is not claimed.
- Zenoh API adaptations include byte payload extraction, FIFO handlers,
  DynamicRuntime and configuration handling. See MIGRATION-1.10.2.md.
- rosrust is vendored, not a floating Git submodule. Source provenance recorded
  during migration: ZettaScaleLabs/rosrust, commit
  c9e48ca5be3ebca2fffb7b52dbef4e339512e138. Preserve its LICENSE.
- Original copyright headers, LICENSE and NOTICE.md are retained. The README
  describes this community preview, not upstream downloads or container images.
- Selected upstream fixes in examples, integration-test code, payload handling
  and test helpers are retained to avoid unrelated source regressions.
- The beta.2 key layout is intentionally retained. The later upstream bridge
  namespace option and key segment are not included; see README.md.

## Validation status

- Existing local executable reports 1.10.2 and starts successfully.
- Local migration notes record a successful Zenoh session to a 1.10.2 router.
- No real ROS master was available during that validation: ROS1 discovery,
  bidirectional topics, services, reconnects and custom messages are NOT yet
  validated. A successful Zenoh connection is not an end-to-end ROS1 test.
- Initial automated releases are drafts/prereleases. Review CI logs and run
  ROS1 end-to-end tests before announcing production readiness.
- Independent dynamically loaded plugins require compatible Rust ABI/builds;
  use the standalone bridge. Release packages intentionally omit the .so.

## Build and run

Install the pinned Rust toolchain, a C/C++ compiler, pkg-config and CMake.
The vendored rosrust tree is included; recursive submodule checkout is not needed.

    sh scripts/package.sh
    export ROS_MASTER_URI=http://127.0.0.1:11311
    target/x86_64-unknown-linux-gnu/release/zenoh-bridge-ros1 \
      -m client -e tcp/ROUTER_IP:7447 --no-multicast-scouting

Set ROS_IP or ROS_HOSTNAME correctly for your ROS network. The bridge must
reach the ROS master AND the advertised ROS nodes' TCPROS endpoints.
Do not expose an unauthenticated Zenoh router directly to the Internet.

Docker configuration and image publishing are outside this release scope.
Inherited upstream Dockerfiles are unchanged and have not been validated for
this community adaptation. Use the native executable.

## Licensing

Changes to this distribution retain the upstream EPL-2.0 OR Apache-2.0
license. Dependencies retain their own licenses. LICENSE, NOTICE.md,
source headers and rosrust/LICENSE must not be removed. Eclipse and Zenoh
trademarks belong to their respective owners. No official affiliation is implied.
