# Architecture

**One target. Modular build. Recoverable firmware.**

Target: Banana Pi R3 Mini / MT7986A (Filogic).

```text
ImmortalWrt source (channel-specific pinned commit)
  -> clone -> patch -> feeds -> config
  -> download -> compile -> package
  -> Actions artifacts / signed release review
```

| Layer | Repository |
| --- | --- |
| Build orchestration | [compile.sh](compile.sh), `lib/`, `stages/` |
| Channel selection | `config/*/version.json` |
| Device tree and source changes | `patch/` |
| P310 trial | `packages/p310-nvme/`, [P310-NVME.txt](P310-NVME.txt) |
| Automation | `.github/workflows/` |
| System updates | `scripts/update-script.sh`, [SECURITY.md](SECURITY.md) |

Stable and oldstable use pinned ImmortalWrt sources; MTK vendor uses the [maintainer's rebase](https://github.com/ManiMaran420/immortalwrt-mt798x-rebase). Optional additional feeds require separate configuration and access. Existing release identifiers, paths and commands remain unchanged. No bootloader or partition changes are introduced by this identity update.

See [DEVELOPMENT.md](DEVELOPMENT.md) for the full technical guide.
