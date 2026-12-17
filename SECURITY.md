# Security policy

Report suspected vulnerabilities privately to the repository owner via GitHub private vulnerability reporting if enabled. Do not post passwords, private keys, modem identifiers, configuration backups or exploit details publicly.

## Signed releases and safe device updates
The updater refuses unsigned builds; the previous automatic bootloader/recovery write path and unsigned index browsing are deliberately retired. The existing firmware build still creates `firmware-info.json` with file hashes and sizes. A trusted release maintainer must review the build, verify the images and sign this exact manifest **on a separate trusted machine**:

```sh
# Generate a key once on the offline signing machine; never commit the secret key.
umask 077
usign -G -p firmware.pub -s firmware.sec
usign -S -s firmware.sec -m firmware-info.json -x firmware-info.json.sig
```

Publish the manifest, signature and corresponding sysupgrade image together. Deliver the public key's fingerprint out of band and install the verified public key at `/etc/bananawrt/firmware.pub` on the router. Do not fetch a key from the untrusted update URL. Provision and protect the private key separately (not on CI). Confirm the board, preserve a recovery backup, and run a dry-run first. A valid signature authenticates the publisher, not the age of a release: manually check the release date and do not downgrade. The updater does not migrate boot geometry, change compatibility versions or write bootloader partitions. Physical test on a recoverable R3 Mini is required before broad distribution.

## Build and publishing
External publishing to the inherited upstream CDN is disabled in this fork. Build artifacts remain available through the current repository’s Actions. Before introducing a fork-owned publisher, use verified FTPS (certificate and protected data channel required) or SFTP. If the endpoint lacks FTPS, publication must fail; migrate to SFTP or a validated FTPS server before enabling uploads. The inherited CDN is not necessarily owned by this fork, so only configure publishing credentials for a server you control and have authorization to use. Rotate previously exposed transport credentials as appropriate. Use GitHub-hosted runners for public fork jobs; private feed access should use a short-lived read-only token. Do not expose production signing keys or upload credentials to untrusted PRs. Pin external actions and dependencies after independently verifying their commit IDs. Publish a signed release only after reviewing its build, SBOM, artifact contents and license obligations.
