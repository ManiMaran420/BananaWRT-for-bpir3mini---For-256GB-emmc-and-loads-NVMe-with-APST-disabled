<div align="center">
  <img src="assets/banner.svg" alt="AetherWRT — Beyond the Limits" width="720">
</div>

# AetherWRT

**Unlock hardware. Remove unnecessary limits. Maximize control.**

An independent fork of [SuperKali/BananaWRT](https://github.com/SuperKali/BananaWRT), developed as embedded networking firmware for the **Banana Pi R3 Mini** (MediaTek MT7986A).

## Purpose

Minimal. Powerful. Secure. Open.

- **Storage:** experimental expanded eMMC and NVMe support.
- **Connectivity:** inherited 5G modem, APN, SMS and network management; broader modem validation planned.
- **Hardware:** thermal management, recovery and optimization.
- **Vision:** routing, storage and edge computing in one lightweight platform.

The Crucial P310 delayed-probe/APST-disabled trial is **opt-in and experimental**; repeatable cold-boot reliability and the cause of the issue are not established. See [trial evidence and recovery](P310-NVME.txt). The 256 GB eMMC upgrade is a hardware-specific development target, not a universal compatibility guarantee.

## Build & install

- [Build instructions](DEVELOPMENT.md) — existing `./compile.sh` orchestrator.
- [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md).
- [Security and signed updates](SECURITY.md) — verify releases and retain recovery backups before flashing.
- [Fork Actions artifacts](https://github.com/ManiMaran420/BananaWRT-for-bpir3mini---For-256GB-emmc-and-loads-NVMe-with-APST-disabled/actions) — check the build and its provenance; artifacts are not automatically trusted releases.
- [Original BananaWRT guide](UPSTREAM.md) — upstream channels, hardware, installation and download references.

**No independent AetherWRT firmware release is implied by this branding update.** Existing runtime names, build scripts and update commands remain BananaWRT-compatible.

## Credits & licensing

Derived from [SuperKali/BananaWRT](https://github.com/SuperKali/BananaWRT), [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) and [OpenWrt](https://openwrt.org/). Original work by P3TERX, SuperKali and upstream contributors remains credited.

**Special thanks to [SuperKali](https://github.com/SuperKali), the original developer of BananaWRT, for his outstanding work and for providing the foundation that made AetherWRT possible. Full respect and credit to P3TERX, the upstream developers and the open-source community.**

[MIT license](LICENSE) for the repository's MIT-covered work; firmware components retain their own licenses. See [NOTICE](NOTICE.md).

**Independent development. Open foundations. No unnecessary limits.**
