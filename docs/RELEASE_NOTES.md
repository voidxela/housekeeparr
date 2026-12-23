# v0.1.0-alpha.1 — draft release notes

The first native preview of Housekeeparr is intended for evaluation, not a stable V1 release.

## Included

- Persistent observations and evidence-based findings for Sonarr, Radarr, qBittorrent, Transmission, Deluge and rTorrent.
- A local web interface and equivalent headless CLI, synthetic demo, source scorecard and coverage explanations.
- Recovery planning and opt-in bounded actions with durable journals, crash reconciliation, explicit policy and version-line prerequisites, preserved payloads and review holds.
- Remediation of journal failure propagation, reverse-proxy exposure, cooldown persistence, fairness and shared-host resource costs.

## Limitations

Start with observe mode. Only the documented compatibility combinations have released-instance evidence; not everything described by the V1 specification is implemented or verified. Multi-item, partial-pack and other workflows have specific limits in the matrix. New version lines are observe-only by default. The conditional correlated-stall horizon, seeding evidence and refusal-classification investigations remain open; existing conservative behavior is retained. Docker and the stable V1 release are out of scope. Do not use this alpha in production without independently assessing its suitability.

## Publication gates

This document is a draft; do not tag or publish until approval. The exact reviewed source must pass build, vet, formatting, unit and contract tests, journal and observe-only regressions, Linux native binary smoke tests on every advertised architecture, and independent review of documentation, private details and existing released-instance evidence. Race tests must pass on a supported amd64 runner. No real customer services or downloads are used for these checks. Build archives and SHA-256 sidecars from the approved commit with the verified toolchain and inspect them before upload. If any gate fails, leave the release draft and report the blocker.
