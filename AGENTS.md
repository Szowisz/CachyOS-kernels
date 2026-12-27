# CachyOS-kernels AGENTS.md

> **Repo**: Gentoo overlay for CachyOS kernel ebuilds (sources, dist-kernel, binary, virtuals)
> **Packaging/version metadata**: https://github.com/CachyOS/linux-cachyos
> **Canonical patch and kernel sources**: https://github.com/CachyOS/kernel-patches and https://github.com/CachyOS/linux

---

## Highest-Priority Work — Do This Before Routine Version Bumps

### 1. Audit every ebuild against upstream for complete synchronization

**The first responsibility of every update pass is to verify that the ebuild contents still match upstream, not merely that package versions match.** Compare every relevant ebuild with the current upstream packaging metadata, source trees, release assets, patch sets, configuration fragments, and binary mirror contents. Track upstream additions, removals, renames, and behavior changes downstream in the same pass.

At minimum, audit:
- USE flags and scheduler/kernel variants
- patch selection and application order
- Kconfig/config-fragment wiring and defaults
- dependencies, source URIs, release/pkgrel mappings, and binary asset names
- installed files, package splits, build options, and mutually exclusive combinations

Do not copy an old ebuild, change only its version, and assume it is current. For every capability that `linux-cachyos` packaging exposes (see section 2), identify the corresponding ebuild USE flag/logic, or document a concrete compatibility reason for excluding it. When upstream removes or renames functionality, remove or rename the stale downstream flag, conditional branch, patch reference, and distfile entry as appropriate. Whenever a package adds, removes, or renames a local USE flag, update its `metadata.xml` flag description in the same change. The audit must cover `cachyos-sources`, `cachyos-kernel`, and `cachyos-kernel-bin` independently because their upstream feature sets can differ.

### 2. USE flags follow `linux-cachyos` packaging, not every patch in the patch repositories

**The USE-flag surface of `cachyos-sources`/`cachyos-kernel` mirrors what `linux-cachyos` packaging actually lets a user select for the target version.** Do not index every patch or config fragment that exists in `CachyOS/kernel-patches` or `CachyOS/linux`. The sources of truth for USE flags are, at the pinned `CACHYOS_CONFIGS_COMMIT`:
- the `: "${_option:=default}"` build options and their documented values in `linux-cachyos/PKGBUILD` and `linux-cachyos-lts/PKGBUILD` (for example `_cpusched`, `_HZ_ticks`, `_tickrate`, `_preempt`, `_hugepage`, `_processor_opt`, `_use_llvm_lto`, `_use_kcfi`, `_per_gov`, `_tcp_bbr3`, `_cc_harder`, `_build_debug`, `_autofdo`, `_propeller`);
- the package variant directories (for example `linux-cachyos-bore`, `-bmq`, `-eevdf`, `-rt-bore`, `-server`, `-deckify`, `-hardened`, `-lts`) and the config/patch differences each one selects;
- `.SRCINFO` where it reflects the above.

On each update pass, diff those PKGBUILD options and variant directories against the previous pinned commit. Add, rename, or retire USE flags (with `REQUIRED_USE` and `metadata.xml`) only for changes found there. Use `CachyOS/kernel-patches` and `CachyOS/linux` only to obtain and pin the patches/configs that those packaging options select, and to check per-version applicability.

Not USE flags:
- patches, drivers, sysctls, or Kconfig choices that the selected CachyOS patchset/config always applies. Keep them with upstream defaults; do not split them into toggles;
- patches or config fragments that exist only in `kernel-patches`/`CachyOS/linux` and are not selectable through PKGBUILD options or a variant directory (for example unpackaged schedulers, governors, compiler plugins, drivers, or experimental APIs).

Allowed exceptions (the only USE flags permitted outside PKGBUILD/variants):
- the Project C scheduler family beyond PKGBUILD's `bmq`: `pds` and `bmq-lfbmq` (`prjc`/`prjc-lfbmq`);
- the legacy MuQSS scheduler: `muqss`. Keep it while the pinned `kernel-patches` MuQSS patch applies to the exact release; drop it only for a reproduced incompatibility;
- the AUFS union filesystem: `aufs` (`kernel-patches` `misc/0001-aufs-*.patch`, `AUFS_FS=m`). Same retention rule as `muqss`;
- size optimization: `os` (`CC_OPTIMIZE_FOR_SIZE`), the alternative to PKGBUILD's `_cc_harder` (`o3`) in `?? ( o3 os debug )`;
- Rust support (downstream-only USE): `rust` (`CONFIG_RUST` plus the `DRM_PANIC_SCREEN_QR_CODE` panic screen), on by default to match the CachyOS config; turning it off avoids the Rust kernel toolchain and requires plain `dev-util/pahole` under LTO;
- THP defragmentation (`cachyos-sources` only): `+hugepage-defrag-madvise` restores Linux's `madvise` defrag default without changing THP eligibility. Disable it to keep the kernel's original policy;
- existing overlay-specific flags already shipped by this overlay or gentoo-zh.
Adding any other exception requires explicit user approval and must be added to this list in the same change.

**gentoo-zh sync:** Maintain `cachyos-sources` here first, then sync it to gentoo-zh. Keep packaging and kernel behavior aligned; only the overlay-specific notices and gentoo-zh’s CJKTTY support differ. Put the shipping overlay’s bug-report URL in `pkg_setup()` (`Szowisz/CachyOS-kernels` here; `gentoo-zh/overlay` there). Direct confirmed upstream kernel bugs to CachyOS.

**gentoo-zh dependency check:** On every `cachyos-sources` sync, including revision-only updates, compare `dev-util/pahole-cachyos` against the gentoo-zh PR worktree based on the latest upstream branch. From this repo root, set `GENTOO_ZH` to that worktree and run:

```bash
diff -ru "dev-util/pahole-cachyos" "${GENTOO_ZH:?}/dev-util/pahole-cachyos"
```

Review revision, ebuild, patch, metadata and Manifest differences. Sync missing fixes in the same pass or link an existing PR and verify it lands before declaring sync complete. Record intentional differences in the PR. After a `pahole-cachyos` change, verify that `env -i ldd /usr/libexec/pahole-cachyos/bin/pahole` on the target installation resolves every `libdwarves*.so` under `/usr/libexec/pahole-cachyos/`. A successful `--version` can hide fallback to system libraries.

**gentoo-zh CJKTTY:** Retain `cjk`/`cjk32` through gentoo-zh’s `cjktty.eclass`; follow its `.agents/rules/kernels.md` to select and verify `CJKTTY_PV`. Test both `USE=cjk` and `USE="cjk cjk32"` on the target releases and regenerate the gentoo-zh Manifest before updating the PR.

Mutually exclusive alternatives stay selectable, never applied together: encode conflicts/dependencies in `REQUIRED_USE`, verify per-kernel-version applicability, and fail clearly for unsupported combinations.

Keep an explicit inventory for each update:

```text
PKGBUILD option / variant directory / listed exception -> ebuild USE flag and implementation
                                                       -> or documented technical exclusion
```

Before declaring an update complete, diff that inventory against the previous pass so new packaging options are exposed and removed ones are retired.

Convergence: ebuilds published before this rule may carry USE flags outside this scope. Do not edit already-published ebuilds for this. In the next version update pass, create the new ebuilds without those flags (always-applied upstream defaults stay applied; non-default extras are dropped), remove the matching `metadata.xml` entries and unused overlay rebase patches, and state the removed flags in the commit message. Regenerate manifests and run the applicable prepare/package/unpack tests after changing feature coverage.

---

## Package Architecture

```
app-admin/
  cachyos-settings/      # CachyOS system settings/configuration package
  ananicy-cpp/           # Ananicy C++ service bundled with CachyOS rules
sys-kernel/
  cachyos-sources/       # kernel-2.eclass — only installs source, no build
  cachyos-kernel/        # kernel-build.eclass — builds & installs full kernel
    files -> ../cachyos-sources/files   # SYMLINK: shares patches/configs
  cachyos-kernel-bin/    # kernel-install.eclass — downloads pre-built binaries
virtual/
  dist-kernel/           # virtual to resolve dist-kernel providers
  cachyos-sources/       # virtual for cachyos kernel source
  linux-sources/         # virtual for linux kernel source
```

**Critical**: `cachyos-kernel/files` is a symlink to `cachyos-sources/files`. All version-specific patches and configs are shared.

---

## Version Update Trigger

**Follow upstream `linux-cachyos` commits and CachyOS `linux` release tags**, NOT kernel.org releases.

Upstream pages:
- Version/config commits: https://github.com/CachyOS/linux-cachyos/commits/
- Pre-patched releases and same-version source tag bumps: https://github.com/CachyOS/linux/releases

Each `linux-cachyos` commit message describes which versions were bumped, e.g.:
- `7.0.3-1 && 6.18.26-1` → create ebuilds for 7.0.3 and 6.18.26 only
- `6.19.12-1 && 6.18.22-1` → create ebuilds for 6.19.12 and 6.18.22 only

Check the mainline and LTS PKGBUILDs separately. Map `pkgrel=N` to Gentoo revision `r(N-1)`. Pin `CACHYOS_TAGREL` to the published source suffix `_tagrel` for the URI, unpack directory and `MY_P`. Never derive the source suffix from `PR`. For example, `pkgrel=2` and `_tagrel=1` give `7.3.9-r1` and `6.18.68-r1` but both download `-1.tar.gz`.

Check `CachyOS/linux` releases independently. If a newer source tag precedes the packaging change, use the next free revision and pass the verified suffix via `--tagrel`. Check the binary mirror separately: its pkgrel can differ from both values.

Do NOT auto-generate ebuilds for other kernel.org versions (6.12, 6.6, etc.) just because they exist on kernel.org.

**Also check `app-admin/cachyos-settings` and `app-admin/ananicy-cpp` during every CachyOS update pass.** They are not tied to kernel versions, but they are part of the overlay's CachyOS package set and can be bumped independently:
- `app-admin/cachyos-settings` tracks upstream `CachyOS/CachyOS-Settings` tags/releases.
- `app-admin/ananicy-cpp` tracks upstream `ananicy-cpp/ananicy-cpp` tags/releases and the bundled `CachyOS/ananicy-rules` commit.

---

## Step-by-Step Update Workflow

### 1. cachyos-sources (always first)

```bash
# Prefer an explicit version derived from linux-cachyos commits + CachyOS/linux releases:
python3 ./sys-kernel/cachyos-sources/script/update_ebuild.py --version 7.1.4-r1

# For LTS versions, specify --lts and --version:
python3 ./sys-kernel/cachyos-sources/script/update_ebuild.py --lts --version 6.18.26

# The updater reads pkgrel and _tagrel from the pinned PKGBUILD.
# For a verified release-only bump, specify --tagrel explicitly.
# The no-argument mode consults kernel.org and is NOT authoritative for this overlay.
# Use it only for diagnostics, never as the update trigger:
python3 ./sys-kernel/cachyos-sources/script/update_ebuild.py --dry-run
```

The script does:
- Creates ebuild from latest template
- Checks that the pinned upstream PKGBUILDs still carry the expected package options
- Pins `CACHYOS_PATCHES_COMMIT` and `CACHYOS_CONFIGS_COMMIT`
- Regenerates the Manifest for commit-pinned GitHub `SRC_URI` patch/config files

**Manually verify after script runs:**
- `K_GENPATCHES_VER` aligns with official `gentoo-sources` when Gentoo has published the matching version (see Genpatches section below); if Gentoo has not caught up but CachyOS upstream has, follow the CachyOS upstream target and document the temporary Gentoo-reference gap
- Every upstream patch/config used by the ebuild has a commit-pinned `SRC_URI` and unique distfile name
- Apply-test each exposed variant; keep a concrete technical exclusion when an upstream patch does not apply to the exact source release
- Verify the package revision and the `CACHYOS_TAGREL` source release independently.

### 2. cachyos-kernel

```bash
# Copy from latest kernel ebuild
cp cachyos-kernel-<OLD_VER>.ebuild cachyos-kernel-<NEW_VER>.ebuild

# Update these values from cachyos-sources:
#   GENPATCHES_VER          ← K_GENPATCHES_VER (from sources ebuild)
#   ZFS_COMMIT              ← ZFS_COMMIT (from sources ebuild)
#   CACHYOS_PATCHES_COMMIT  ← same pin as sources ebuild
#   CACHYOS_CONFIGS_COMMIT  ← same pin as sources ebuild
#   CACHYOS_TAGREL         ← same source tag suffix as sources ebuild
#   PDEPEND                 ← auto: >=virtual/dist-kernel-${PV}

# Generate manifest
ebuild sys-kernel/cachyos-kernel/cachyos-kernel-<VERSION>.ebuild manifest

# Test (unpack + prepare only, NO build):
sudo ebuild sys-kernel/cachyos-kernel/cachyos-kernel-<VERSION>.ebuild clean prepare
```

**Important**: The kernel ebuild may reference shared patch directories like `${FILESDIR}/6.19.0/misc/0002-fix-autofdo-propeller-lto-thin-dist.patch`. Ensure these shared patch dirs exist in `cachyos-sources/files/` (the symlink resolves them).

### 3. cachyos-kernel-bin

**Track the latest mainline, LTS, hardened and Easy Anti-Cheat (`eac`) binary builds.** Keep separate hardened or EAC ebuilds only if their versions differ. EAC is binary-only and uses baseline `x86_64`, not `x86_64_v3`. At the same version, include `eac` in the mainline variant choice and select the baseline kernel and headers together. Otherwise use a standalone EAC ebuild with `IUSE="+eac debug"` and `REQUIRED_USE="^^ ( eac )"`. Drop any other old bin ebuild in the same commit, before `ebuild manifest`.

**Redistribute the `.pkg.tar.zst` files from `https://github.com/Szowisz/CachyOS-kernels` releases.** CachyOS deletes old mirror files, which breaks `SRC_URI`. The source tarball stays on `CachyOS/linux` releases. The release tag is `cachyos-kernel-bin-${PV}` when `PR=r0`, otherwise `cachyos-kernel-bin-${PV}-${PR}`.

On each bin update, after the ebuild's `SRC_URI` is known:
1. From the CachyOS mirror, download only the kernel and headers packages that `SRC_URI` names. Skip nvidia, zfs, r8125, and dbg.
2. `gh release create <tag>` and upload those files. Never delete or replace an existing release. Updates only add a release.
3. `ebuild manifest` after the upload. It fetches from the release.

For each new version, the bin packages may have DIFFERENT scheduler variant availability on CachyOS mirrors. Always check:
```bash
curl -s https://mirror.cachyos.org/repo/x86_64_v3/cachyos-v3/ | \
  grep -oP "linux-cachyos[^\"]*-${VERSION}-${PKGREL}-x86_64_v3\.pkg\.tar\.zst" | sort -u
```

The USE flags must match exactly what's available on the mirror. If a variant (e.g., `cachyos-hardened`, `deckify`) doesn't exist for this version, remove it from IUSE/REQUIRED_USE/SRC_URI.

### 3a. cachyos-kernel-bin Variant Coverage Rules

**Core principle: the ebuild MUST cover every upstream bin variant available on the mirror.**

Every time a new bin ebuild is created, check all available packages on the CachyOS mirror:
```bash
curl -s https://mirror.cachyos.org/repo/x86_64_v3/cachyos-v3/ | \
  grep -oP "linux-cachyos[^\"]*-${VERSION}-${PKGREL}-x86_64_v3\.pkg\.tar\.zst" | sort -u
```

IUSE / REQUIRED_USE / SRC_URI must precisely cover all combinations on the mirror. If a variant (e.g., `cachyos-hardened`, `deckify`) doesn't exist for this version, remove it from the ebuild. Conversely, if it exists, it MUST be added.

**LTO / GCC USE flags follow the same principle:** only provide `lto` or `gcc` USE when the mirror has the corresponding packages. For example, 6.18.26 LTS only has `linux-cachyos-lts` (no lto variant), so the ebuild does not need an `lto` USE.

**Variant selection uses `^^ ( ... )` mutual exclusion:** even when only one variant option exists for a version (e.g., hardened-only or lts-only), use this pattern for structural consistency.

Typical IUSE per version:

| Version | Mirror variants | IUSE | REQUIRED_USE |
|---------|----------------|------|-------------|
| Mainline (7.x) | cachyos/default (lto or gcc), bore, bmq, eevdf, rt-bore, server, deckify, cachyos-hardened as mirror provides; scheduler variants usually have lto/non-lto | `+cachyos bore bmq eevdf rt-bore server deckify cachyos-hardened +lto gcc debug` | `^^ ( cachyos bore bmq eevdf rt-bore server deckify cachyos-hardened ) ?? ( lto gcc ) cachyos? ( || ( lto gcc ) ) gcc? ( cachyos )` |
| 6.19.x (hardened-only) | hardened + hardened-lto | `hardened lto debug` | `hardened` |
| 6.18.x (LTS) | lts (single package, no lto) | `lts debug` | `lts` |
| EAC, when its version differs | `linux-cachyos-eac` baseline `x86_64` only | `+eac debug` | `^^ ( eac )` |

**Variant → package name mapping reference:** see `sys-kernel/cachyos-kernel-bin/AGENT.md`.

**Checklist for new bin ebuilds:**
1. Check mirror for all available variants and their lto/non-lto combinations
2. Set IUSE to cover all available variants + `lto` (if available) + `gcc` (if available) + `debug`
3. Ensure REQUIRED_USE `^^ ( ... )` includes all variant options
4. Update `_cachyos_pkg_variant()` and verify `_cachyos_variant_suffix()`, `_cachyos_bin_distfile()`, `_cachyos_headers_distfile()` outputs
5. Compare against the previous ebuild: confirm no missing variants, and remove variants not on the mirror
6. Upload the `SRC_URI` kernel and headers packages to a new `Szowisz/CachyOS-kernels` release, then manifest. Do not delete old releases

### 4. virtual/dist-kernel

Maintained in the official Gentoo style (`virtual/dist-kernel` from the gentoo
repo): a `|| ( ... )` provider list, never a hard pin on a single package.
CachyOS providers come first, official dist-kernel providers follow as
fallback so mixed systems can keep using gentoo-kernel/gentoo-kernel-bin:

```ebuild
RDEPEND="
	|| (
		~sys-kernel/cachyos-kernel-${PV%_p*}
		=sys-kernel/cachyos-kernel-bin-${PV%_p*}*
		~sys-kernel/gentoo-kernel-${PV%_p*}
		~sys-kernel/gentoo-kernel-bin-${PV%_p*}
		~sys-kernel/vanilla-kernel-${PV%_p*}
		~sys-kernel/gentoo-kernel-modprep-${PV%_p*}
	)
"
```

Versioning rules (match upstream gentoo practice):

- Plain `dist-kernel-<KERNEL_VER>.ebuild` when the kernel ebuild carries no
  Gentoo revision (`-r0`); use `dist-kernel-<KERNEL_VER>_p<N>.ebuild` only when
  the kernel ebuild is `<KERNEL_VER>-r<N>`. Never emit empty `_p0` suffixes.
- `cachyos-kernel` PDEPEND stays `>=virtual/dist-kernel-${PV}` (official
  form); do not append `_p${PR#r}`.
- The virtual has no SRC_URI, so no Manifest entries are needed
  (`pkgdev manifest` reports up to date).

Use a template that strips `_pN` from every provider atom. The suffix belongs to the virtual, not the provider version.

### 5. app-admin/cachyos-settings (check every update pass)

`app-admin/cachyos-settings` is not tied to kernel PVs, but should be checked whenever refreshing CachyOS packages:

```bash
# Check current upstream tags/releases:
git ls-remote --tags --sort='v:refname' https://github.com/CachyOS/CachyOS-Settings.git 'refs/tags/*' | tail

# If newer than the overlay ebuild, copy the latest ebuild and update manifest:
cp app-admin/cachyos-settings/cachyos-settings-<OLD_VER>.ebuild \
   app-admin/cachyos-settings/cachyos-settings-<NEW_VER>.ebuild
ebuild app-admin/cachyos-settings/cachyos-settings-<NEW_VER>.ebuild manifest
```

After bumping, verify the installed file layout still matches the ebuild (`src_install`) because upstream may add/remove config directories, systemd units, udev rules, or optional zram/X11 files.

### 6. app-admin/ananicy-cpp (check every update pass)

`app-admin/ananicy-cpp` packages Ananicy C++ plus CachyOS' bundled ananicy rules. Check both upstreams whenever refreshing CachyOS packages:

```bash
# Check current upstream app tags/releases:
git ls-remote --tags --sort='v:refname' https://gitlab.com/ananicy-cpp/ananicy-cpp.git 'refs/tags/v*' | tail

# Check current CachyOS rules commit:
git ls-remote https://github.com/CachyOS/ananicy-rules.git HEAD
```

Update rules:
- If upstream `ananicy-cpp` has a newer tag, copy the latest ebuild to the new Gentoo PV and regenerate Manifest.
- Always compare `ANANICY_COMMIT` with `CachyOS/ananicy-rules` `HEAD`; when bumping the app, update `ANANICY_COMMIT` to the current rules commit unless there is a known compatibility reason not to.
- If only `CachyOS/ananicy-rules` changed and `ananicy-cpp` did not, create a revision bump (e.g. `ananicy-cpp-<PV>-r1.ebuild`) instead of editing an existing ebuild in place, then update `ANANICY_COMMIT` and Manifest.
- Preserve `MYPV="${PV/_rc/-rc}"`; upstream archive names use `-rc` while Gentoo PVs use `_rc`.
- After bumping, verify `SRC_URI` fetches both the GitLab app archive and the GitHub rules archive, and verify `src_install` still installs the OpenRC init script plus `/etc/ananicy.d` rules.

```bash
cp app-admin/ananicy-cpp/ananicy-cpp-<OLD_VER>.ebuild \
   app-admin/ananicy-cpp/ananicy-cpp-<NEW_VER>.ebuild
# edit ANANICY_COMMIT if the rules commit changed
ebuild app-admin/ananicy-cpp/ananicy-cpp-<NEW_VER>.ebuild manifest
```

---

## Genpatches Version Alignment

**When official Gentoo `gentoo-sources` has the matching version, the genpatches version MUST match it.** If CachyOS upstream publishes a target before Gentoo adds the matching `gentoo-sources`/`gentoo-kernel` ebuilds, still follow the CachyOS upstream trigger; use the latest available matching-branch genpatches tarballs, document the Gentoo-reference gap in the update notes, and re-check alignment when Gentoo catches up.

The auto-generated version from `update_ebuild.py` can be WRONG (especially for LTS). Always verify when a reference exists:

```bash
# Check the official version:
grep 'K_GENPATCHES_VER' /var/db/repos/gentoo/sys-kernel/gentoo-sources/gentoo-sources-<VERSION>.ebuild

# Fix if needed:
sed -i 's/K_GENPATCHES_VER="<wrong>"/K_GENPATCHES_VER="<correct>"/' cachyos-sources-<VERSION>.ebuild
```

For `cachyos-kernel`, cross-reference with `gentoo-kernel`:
```bash
grep 'PATCHSET' /var/db/repos/gentoo/sys-kernel/gentoo-kernel/gentoo-kernel-<VERSION>.ebuild
```

---

## Cleanup Rules

**Delete ebuilds whose version does NOT exist in the corresponding official Gentoo package, except for the current CachyOS upstream target when Gentoo has not caught up yet:**

| Our package | Reference package |
|-------------|------------------|
| `cachyos-sources` | `/var/db/repos/gentoo/sys-kernel/gentoo-sources/` |
| `cachyos-kernel` | `/var/db/repos/gentoo/sys-kernel/gentoo-kernel/` |
| `cachyos-kernel-bin` | Keep latest mainline + latest LTS (if upstream has one) + latest mirrored hardened coverage if separate |
| `virtual/dist-kernel` | Align with kernel cleanup |

Match by kernel version (ignore `-rN` revision suffix):
```bash
# Example: check if version should exist
ls /var/db/repos/gentoo/sys-kernel/gentoo-sources/gentoo-sources-<VER>.ebuild 2>/dev/null
```

When deleting:
1. Remove the `.ebuild` file
2. Remove `files/<VERSION>/` directory (if not shared)
3. Remove `files/<VERSION>-rN/` directories (for revision-specific files)
4. **Do NOT remove shared patch directories** like `files/6.19.0/`, `files/6.18.10/`
5. Regenerate Manifest: `ebuild <latest.ebuild> manifest`

---

## Git Commit Convention

Use `pkgdev commit --signoff` for all commits. Split into two commits:

### Commit 1: Version update
```bash
# Stage all new/modified files (ebuilds, files dirs, manifests, app-admin packages, virtual/dist-kernel, AGENTS.md)
git add -v app-admin/cachyos-settings/ app-admin/ananicy-cpp/
git add -v sys-kernel/cachyos-sources/ sys-kernel/cachyos-kernel/ sys-kernel/cachyos-kernel-bin/
git add -v virtual/dist-kernel/ AGENTS.md

# Format: sys-kernel: update CachyOS kernels to <V1>, <V2> and <V3> (<bin>)
pkgdev commit --signoff -m "sys-kernel: update CachyOS kernels to <VERSION1>, <VERSION2> and <VERSION3> (bin)"
```

### Commit 2: Cleanup
```bash
# Stage deleted files (git auto-stages deletions, just commit)
# Format: sys-kernel: drop old versions, <range1>, <range2>, ...
pkgdev commit --signoff -m "sys-kernel: drop old versions, <deleted version ranges>"
```

**Message format** follows existing convention, e.g.:
- `sys-kernel: update CachyOS kernels to 6.18.26, 7.0.3`
- `sys-kernel: update CachyOS kernels to 6.18.25, 7.0.2 and 7.0.1 (bin)`
- `sys-kernel: drop old versions, 6.6.64-72, 6.19.0-10, ...`
- `app-admin/ananicy-cpp: update to 1.2.1`
- `app-admin/ananicy-cpp: revbump for CachyOS ananicy rules`

---

## Testing

### cachyos-sources (full test):
```bash
# Prefer this to avoid sudo and keep build files in repo-owned path (easy to inspect):
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild sys-kernel/cachyos-sources/cachyos-sources-<VER>.ebuild clean package

# Legacy:
sudo ebuild sys-kernel/cachyos-sources/cachyos-sources-<VER>.ebuild clean package
```

### cachyos-kernel (prepare only, NEVER build):
```bash
# Prefer this to avoid sudo and keep build files in repo-owned path:
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild sys-kernel/cachyos-kernel/cachyos-kernel-<VER>.ebuild clean prepare

# Legacy:
sudo ebuild sys-kernel/cachyos-kernel/cachyos-kernel-<VER>.ebuild clean prepare
```

### cachyos-kernel-bin (unpack only):
```bash
# Prefer this to avoid sudo and keep build files in repo-owned path:
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild sys-kernel/cachyos-kernel-bin/cachyos-kernel-bin-<VER>.ebuild clean unpack

# Legacy:
sudo ebuild sys-kernel/cachyos-kernel-bin/cachyos-kernel-bin-<VER>.ebuild clean unpack
```

### virtual/dist-kernel (manifest check only):
```bash
# Optional non-root run when needed:
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild virtual/dist-kernel/dist-kernel-<VER>.ebuild manifest

ebuild virtual/dist-kernel/dist-kernel-<VER>.ebuild manifest
```

### cachyos-settings (install test):
```bash
# Prefer repo-owned tempdir for easy inspection:
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild app-admin/cachyos-settings/cachyos-settings-<VER>.ebuild clean install

# Legacy:
sudo ebuild app-admin/cachyos-settings/cachyos-settings-<VER>.ebuild clean install
```

### ananicy-cpp (install test):
```bash
# Prefer repo-owned tempdir for easy inspection:
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild app-admin/ananicy-cpp/ananicy-cpp-<VER>.ebuild clean install

# Legacy:
sudo ebuild app-admin/ananicy-cpp/ananicy-cpp-<VER>.ebuild clean install
```

---

## Commit

After all tests pass and manifests are regenerated:

```bash
# First commit: version update (add new ebuilds, files, manifests, app-admin packages, virtual, AGENTS.md)
git add -v app-admin/cachyos-settings/ app-admin/ananicy-cpp/ sys-kernel/cachyos-sources/ sys-kernel/cachyos-kernel/
git add -v virtual/dist-kernel/ AGENTS.md
pkgdev commit --signoff -m "sys-kernel: update CachyOS kernels to <V1>, <V2> and <V3>"

# Second commit: cleanup old versions (removed ebuilds, files dirs, manifests)
pkgdev commit --signoff -m "sys-kernel: drop old versions, <deleted ranges>"
```

### Publish this overlay

After testing and committing, check `origin/main..main` for unrelated work. Push the update to `Szowisz/CachyOS-kernels` with `git push origin main` and verify the remote SHA. Stop on divergence; never force-push main. A gentoo-zh PR does not replace this push.

### Bin kernel commit (single atomic commit)

**Bin kernel updates must be in a single commit** that includes both adding new ebuilds and removing old ones. This is because `ebuild manifest` on an old bin version will fail once upstream stops hosting those binaries, making separate add/drop commits break bisection and reproducibility.

```bash
# Single commit: add new bin ebuilds + remove old bin ebuilds + regenerate Manifest
git add -v sys-kernel/cachyos-kernel-bin/
pkgdev commit --signoff -m "sys-kernel: update CachyOS kernels to <V1>, <V2> and <V3> (bin)"
```

---

## USE Flags

### Version-dependent USE flags

Some USE flags only exist for certain kernel versions (for example `cachyos-hardened`, `bmq-lfbmq`, `deckify`). `update_ebuild.py` copies the template's USE surface unchanged; add or drop such flags by hand from the PKGBUILD/variant audit above, and let the CI merge matrix prove each exposed flag applies and compiles.

When manually creating kernel ebuilds, sync USE flag changes from the corresponding `cachyos-sources` ebuild.

### Bin kernel USE flags

For `cachyos-kernel-bin`, USE flags must reflect the exact combinations available on CachyOS mirrors. Each binary variant (`cachyos`, `bore`, `bmq`, `eevdf`, `cachyos-hardened`, `deckify`, `rt-bore`, `server`, `lts`) may or may not have LTO/non-LTO/GCC variants available at a given version.

---

## Common Pitfalls

### Permission-friendly ebuild troubleshooting

在排障时可直接指定 portage 临时工作目录，避免 `sudo ebuild` 产生的权限问题并便于直接读取构建日志：

```bash
# 统一建议在仓库根执行
mkdir -p .ci/portage-tmp
PORTAGE_TMPDIR="$PWD/.ci/portage-tmp" ebuild ... clean prepare
# 或 clean unpack/test/package 按需替换
```



1. **Don't blindly update all kernel.org versions** — only follow upstream linux-cachyos commits
2. **Genpatches version from the script may be wrong** for LTS — always verify against gentoo-sources
3. **Shared patch directories** (`files/6.19.0/`, `files/6.18.10/`) are version-independent — don't delete during cleanup
4. **cachyos-kernel/files is a symlink** to cachyos-sources/files — changes to one affect both
5. **cachyos-kernel-bin keeps latest mainline + latest LTS + separate hardened or `eac` coverage** — remove other old bin ebuilds. Every upstream bin variant on that version must be a USE flag; if the mirror lacks an lto variant, omit `lto`. Fetch `.pkg.tar.zst` from this repo's GitHub releases, and do not delete those releases
6. **Manifest must be regenerated** after adding/removing any ebuild
7. **`ebuild ... manifest` may need sudo** for binpkgs directory access

---

## File Reference

```
sys-kernel/cachyos-sources/
  script/update_ebuild.py    # creates ebuilds and pins upstream patch/config commits
  files/                     # overlay-owned patches/scripts; upstream files come from SRC_URI

sys-kernel/cachyos-kernel/
  files -> ../cachyos-sources/files   # SYMLINK

sys-kernel/cachyos-kernel-bin/
  AGENT.md                    # detailed bin kernel guide

app-admin/cachyos-settings/
  cachyos-settings-*.ebuild   # CachyOS settings/config package

app-admin/ananicy-cpp/
  ananicy-cpp-*.ebuild        # Ananicy C++ service with CachyOS rules

Upstream:
  https://github.com/CachyOS/linux-cachyos/commits/    # version bump trigger
  https://github.com/CachyOS/linux/releases             # pre-patched tarballs
  https://github.com/CachyOS/kernel-patches             # patch source
  https://github.com/CachyOS/CachyOS-Settings           # settings package tags/releases
  https://gitlab.com/ananicy-cpp/ananicy-cpp            # ananicy-cpp source tags/releases
  https://github.com/CachyOS/ananicy-rules              # bundled CachyOS ananicy rules
  https://mirror.cachyos.org/repo/                      # binary packages

Reference (read-only):
  /var/db/repos/gentoo/sys-kernel/gentoo-sources/       # genpatches alignment
  /var/db/repos/gentoo/sys-kernel/gentoo-kernel/        # kernel genpatches cross-ref
  /var/db/repos/gentoo/sys-kernel/gentoo-kernel-bin/    # bin kernel reference
```
