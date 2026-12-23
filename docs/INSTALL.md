# Native installation (alpha)

This first preview targets Linux. Only architectures whose native CI build and smoke test pass are eligible for the release. Check the release notes for the actual supported artifacts. Containers, Windows and macOS are not qualified for this preview. Use a regular unprivileged account.

## Install a release artifact

After an approved release exists, download the archive for your architecture and the matching `.sha256` file from the same GitHub release. Verify the archive before extraction:

```sh
sha256sum -c housekeeparr-v0.1.0-alpha.1-linux-amd64.tar.gz.sha256
mkdir -p "$HOME/.local/share/housekeeparr"
tar -xzf housekeeparr-v0.1.0-alpha.1-linux-amd64.tar.gz -C "$HOME/.local/share/housekeeparr"
cd "$HOME/.local/share/housekeeparr"
./housekeeparr version
./housekeeparr demo
```

Replace `amd64` with `arm64` if that artifact is qualified and your system is AArch64. The demo does not connect to real services or use an existing state database. Stop the demo with Ctrl+C before continuing.

## Observe your stack safely

1. Stop the demo (Ctrl+C). Copy `housekeeparr.example.toml` to `housekeeparr.toml` in a private directory. Set `mode = "observe"`. Keep every automation workflow disabled.
2. Configure your actual manager and client URLs, IDs and mappings; remove example entries you do not use. Configure secrets with `env:NAME` or `file:/absolute/path` references, never literal credentials or tokens in the TOML. Restrict file permissions. Prefer TLS or a trusted tunnel for remote connections.
3. From the configuration directory, run `./housekeeparr config validate`, then `./housekeeparr check`. Fix validation or connectivity errors before running the worker. These commands do not change manager/client state.
4. Run `./housekeeparr run --once` for an observation cycle, then `./housekeeparr run` for continuous observation. Add `--headless` if you do not want a listener. The optional UI is on `http://127.0.0.1:8484/` with the example configuration.
5. Review `findings`, `connections`, `coverage` and `sources` via the CLI or web interface. Sustained stall diagnosis uses multiple observations and time windows, not one snapshot.

## Safety and upgrading

Do not enable any write workflow until you have reviewed the [compatibility matrix](compatibility.md), confirmed the upstream settings and evaluated previewed effects. The alpha is not a production-readiness claim; keep tested backups of application state and your media managers. Observe mode is intended not to mutate managers or download clients. Explicitly enabled write workflows can blocklist grabs, trigger manager-native searches or stop transfers while retaining their data. No automated payload cleanup is included. When uncertain, stay in observe mode.

Keep state and configuration separate from the binary. Before changing versions, stop the worker and back up its database and configuration together; never replace a database underneath a running worker. Do not assume downgrades can read migrated state. If an upgrade fails, stop, retain the failed state for diagnosis, and restore the matching backed-up binary and state offline. For remote UI deployment, consult [the TLS and proxy guide](../packaging/README.md) before exposing anything beyond loopback.
