#!/usr/bin/env bash
#
# stages/02-patch.sh — apply BananaWRT patches via patch-manager.sh.
#
# Copyright (c) 2024-2026 SuperKali <hello@superkali.me> — MIT.
#

stage_patch() {
    display_subheader "Apply BananaWRT patches"

    local patch_manager="$BANANAWRT_ROOT/scripts/utils/patch-manager.sh"
    if [[ ! -x "$patch_manager" ]]; then
        chmod +x "$patch_manager" 2>/dev/null || true
    fi

    substep "Running patch-manager (dts/files/tree)"
    local log
    log="$(mktemp -t bananawrt-patches.XXXXXX)"
    if GITHUB_WORKSPACE="$BANANAWRT_ROOT" \
        BANANAWRT_VERSION_LINE="$BANANAWRT_VERSION_LINE" \
        "$patch_manager" \
            "$BANANAWRT_IMMORTALWRT_VER" \
            "$BANANAWRT_TRACK" \
            "$BANANAWRT_IMMORTAL_DIR" \
            >"$log" 2>&1; then
        substep_done
        if [[ "${BANANAWRT_DEBUG:-0}" == "1" ]]; then
            sed 's/^/    /' "$log"
        fi
    else
        substep_fail 'patch-manager failed'
        printf '\n%b---- patch-manager output ----%b\n' "$C_DIM" "$C_RESET"
        cat "$log"
        printf '%b-------------------------------%b\n\n' "$C_DIM" "$C_RESET"
        rm -f "$log"
        exit_with_error "patch-manager reported errors"
    fi
    rm -f "$log"
    # Build the quirk into nvme.ko before ImmortalWrt prepares the kernel.
    if [[ "$BANANAWRT_TRACK" == stable && "$BANANAWRT_VERSION_LINE" == v25.12 ]]; then
        local patch_dir="$BANANAWRT_IMMORTAL_DIR/target/linux/mediatek/patches-6.12"
        local name=999-bpi-r3-mini-p310-no-apst.patch
        [[ -d "$patch_dir" ]] || patch_dir="$BANANAWRT_IMMORTAL_DIR/target/linux/mediatek/patches"
        [[ -d "$patch_dir" ]] || exit_with_error "Missing MediaTek 6.12 kernel patch directory"
        install -m 0644 "$BANANAWRT_ROOT/kernel-patches/$name" "$patch_dir/$name" ||
            exit_with_error "Could not stage P310 APST quirk"
        display_alert info "Staged BPI-R3 Mini Crucial P310 APST quirk"
    fi
}
