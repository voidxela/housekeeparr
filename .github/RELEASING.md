# Native alpha publication

A normal pull request runs read-only qualification. Publication is a separate, explicit operation: obtain approval for the exact version, main-branch commit and notes before initiating it. Do not treat a successful build or a merged PR as release authorization.

1. Create a short-lived branch named `release-publish/vX.Y.Z-alpha.N` from the reviewed release workflow revision. That revision may differ from the source being released.
2. Commit just `.github/release-request.json` on that branch with the fields `tag` (matching the branch suffix), `commit` (full SHA already in main) and `notes` (approved release notes including limitations). The branch and file together are the explicit trigger; ordinary PRs, main pushes and tags do not publish.
3. The workflow validates the request and reuses the read-only native verification workflow at the requested source revision. Both Linux architectures must pass. It retains the qualified archives and diagnostics for 14 days.
4. Only the final job receives the repository-scoped write token. It verifies both archives, creates a draft prerelease with four assets, downloads and compares the uploaded bytes, and publishes only after those checks pass. Verify the public release, target tag and checksums before reporting success.

No personal token, browser credentials, repository secret, Docker image or stable release is needed. Do not reuse a tag, overwrite an existing release, or retry a partial draft blindly. If a job leaves a draft, inspect it and resolve its exact state before any further action. Keep the source tag fixed. Use a new version for subsequent releases.
