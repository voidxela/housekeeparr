# Housekeeparr

Housekeeparr monitors personal media-server download queues and library gaps, explains why work is stalled, and can perform carefully bounded recovery through your existing media managers. It uses a single native binary with embedded SQLite and an optional local web interface; no external database or broker is needed.

**v0.1.0-alpha.1 is a planned first preview, not V1-complete.** Start in observe mode. Recovery is experimental and opt-in; this preview is for administrators who can review findings and have backups of their state. It does not delete, move, rename, or re-encode your content.

## What you can try

- Observe Sonarr and Radarr alongside qBittorrent, Transmission, Deluge and rTorrent; see stalled transfers, blocked imports, connection health and evidence behind each finding.
- Review library coverage and source reliability, including missing content and replacement outcomes.
- Preview eligible recovery actions. Outside observe mode, explicitly enabled workflows can perform bounded recovery, partial-import handling and missing-content searches, subject to the documented prerequisites. Ineligible or uncertain actions are held for review; do not assume every version or workflow is supported.

See the [compatibility matrix](docs/compatibility.md) for actual released-instance evidence and limitations, the [implementation status](docs/STATUS.md) for unfinished work, and the [V1 specification](docs/SPEC.md) for intended behavior.

## Quick start

See [native installation and configuration](docs/INSTALL.md). Linux is the target; other platforms and container packaging are not qualified for this first preview. There is no official release artifact until the alpha has been approved.

To build from source, use Go 1.26 or later (the verification workflow pins Go 1.27.4):

```sh
CGO_ENABLED=0 go build -trimpath -o bin/housekeeparr ./cmd/housekeeparr
bin/housekeeparr demo
```

The demo runs on `http://127.0.0.1:8485/` with synthetic data and no external services. For real observation, copy the example TOML, configure connection URLs and secret references, validate the configuration, and run with `mode = "observe"` first.

```sh
bin/housekeeparr config validate
bin/housekeeparr check
bin/housekeeparr run --once
bin/housekeeparr run
```

The CLI and web interface use the same services. The web interface is loopback-only by default and optional; use an SSH tunnel or the documented authenticated TLS/proxy configuration for remote access. Never expose an unauthenticated listener. Keep credentials out of the config and use secret references.

[Development checks](AGENTS.md) · [Deployment options](packaging/README.md) · [License](LICENSE)
