# AetherWRT — Installation and testing

**Target: Banana Pi R3 Mini only. No independent stable firmware is asserted.**

1. Read [hardware and upstream installation](UPSTREAM.md), [build requirements](DEVELOPMENT.md) and [security](SECURITY.md).
2. On a suitable Linux build host, clone this repository, follow the dependency bootstrap in DEVELOPMENT.md, then run `./compile.sh` (interactive) and select the intended version line/track. Use `./compile.sh --help` for current options.
3. Select only a matching R3 Mini eMMC or SPI-NAND image. Verify its exact source, SHA-256, trusted release signature, boot medium and partition layout.
4. Back up bootloader, firmware, configuration and working recovery media before any write. The modified 256 GB eMMC and P310 NVMe trial require separate verification; see [trial evidence](P310-NVME.txt).
5. Use the board-specific [official recovery/flash procedure](https://docs.banana-pi.org/en/BPI-R3_Mini/) for a verified image; do not write bootloader offsets from a generic guide.
6. For signed system-only updates, stage a trusted release and run `bananawrt-update ota /tmp/release --dry-run` first. Do not remove the dry-run flag until the signature, compatibility and rollback are confirmed.
7. Test cold boot, network, modem, eMMC and NVMe behavior. Report actual version, logs and rollback outcome before approving main.

[Release policy](RELEASE-POLICY.md)
