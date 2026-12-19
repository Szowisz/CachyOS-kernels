# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v3

EAPI=8

KERNEL_IUSE_GENERIC_UKI=1

inherit flag-o-matic kernel-install toolchain-funcs

# 7.3.9: the default package and every variant are pkgrel 1.
# The .pkg.tar.zst files are copied onto our GitHub release. SRC_URI must
# not use the CachyOS mirror; upstream deletes old binaries.
CACHYOS_SOURCE_PR="1"
CACHYOS_BIN_PR_DEFAULT="1"
CACHYOS_BIN_PR_VARIANT="1"

MY_P="cachyos-${PV}-${CACHYOS_SOURCE_PR}"
BINPKG_VER_DEFAULT="${PV}-${CACHYOS_BIN_PR_DEFAULT}"
BINPKG_VER_VARIANT="${PV}-${CACHYOS_BIN_PR_VARIANT}"

# r0 has no suffix. -rN keeps -rN. Add a release; never delete an old one.
BIN_RELEASE="cachyos-kernel-bin-${PV}$( [[ ${PR} == r0 ]] || echo -${PR} )"
BINHOST="https://github.com/Szowisz/CachyOS-kernels/releases/download/${BIN_RELEASE}"

DESCRIPTION="Pre-built CachyOS Linux kernel (BORE, LTO, BBR3 and more)"
HOMEPAGE="
	https://github.com/CachyOS/linux-cachyos
	https://github.com/Szowisz/CachyOS-kernels
"

# Source tarball (shared by all variants, needed for modules_prepare)
SRC_URI="
	https://github.com/CachyOS/linux/releases/download/${MY_P}/${MY_P}.tar.gz
"

# EAC is a baseline x86-64 ThinLTO build without an -lto package suffix.
SRC_URI+="
	cachyos? (
		lto? (
			${BINHOST}/linux-cachyos-${BINPKG_VER_DEFAULT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-headers-${BINPKG_VER_DEFAULT}-x86_64_v3.pkg.tar.zst
		)
		gcc? (
			${BINHOST}/linux-cachyos-gcc-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-gcc-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	bore? (
		lto? (
			${BINHOST}/linux-cachyos-bore-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-bore-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-bore-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-bore-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	bmq? (
		lto? (
			${BINHOST}/linux-cachyos-bmq-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-bmq-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-bmq-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-bmq-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	eevdf? (
		lto? (
			${BINHOST}/linux-cachyos-eevdf-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-eevdf-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-eevdf-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-eevdf-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	rt-bore? (
		lto? (
			${BINHOST}/linux-cachyos-rt-bore-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-rt-bore-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-rt-bore-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-rt-bore-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	server? (
		lto? (
			${BINHOST}/linux-cachyos-server-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-server-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-server-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-server-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	deckify? (
		lto? (
			${BINHOST}/linux-cachyos-deckify-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-deckify-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-deckify-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-deckify-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	hardened? (
		lto? (
			${BINHOST}/linux-cachyos-hardened-lto-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-hardened-lto-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
		!lto? (
			${BINHOST}/linux-cachyos-hardened-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
			${BINHOST}/linux-cachyos-hardened-headers-${BINPKG_VER_VARIANT}-x86_64_v3.pkg.tar.zst
		)
	)
	eac? (
		${BINHOST}/linux-cachyos-eac-${BINPKG_VER_VARIANT}-x86_64.pkg.tar.zst
		${BINHOST}/linux-cachyos-eac-headers-${BINPKG_VER_VARIANT}-x86_64.pkg.tar.zst
	)
"

S="${WORKDIR}"

LICENSE="GPL-2"
KEYWORDS="~amd64"
IUSE="+cachyos bore bmq eevdf rt-bore server deckify hardened eac +lto gcc debug"
REQUIRED_USE="
	^^ ( cachyos bore bmq eevdf rt-bore server deckify hardened eac )
	?? ( lto gcc )
	cachyos? ( || ( lto gcc ) )
	gcc? ( cachyos )
	eac? ( lto )
"

RDEPEND="
	!sys-kernel/cachyos-kernel:${SLOT}
"
BDEPEND="
	app-alternatives/bc
	app-alternatives/lex
	dev-util/pahole
	virtual/libelf
	app-alternatives/yacc
	lto? (
		llvm-core/llvm
		llvm-core/clang
		llvm-core/lld
	)
"
PDEPEND="
	>=virtual/dist-kernel-${PV}
"

QA_PREBUILT='*'

# Compute the CachyOS package variant suffix used in distfile names.
# Empty means the default `linux-cachyos` package.
_cachyos_pkg_variant() {
	local variant=""

	if use cachyos; then
		use gcc && variant="gcc"
	elif use bore; then
		variant="bore"
	elif use bmq; then
		variant="bmq"
	elif use eevdf; then
		variant="eevdf"
	elif use rt-bore; then
		variant="rt-bore"
	elif use server; then
		variant="server"
	elif use deckify; then
		variant="deckify"
	elif use hardened; then
		variant="hardened"
	elif use eac; then
		variant="eac"
	fi

	if [[ -n ${variant} && ${variant} != gcc && ${variant} != eac ]] && use lto; then
		variant+="-lto"
	fi

	echo "${variant}"
}

# Compute the CachyOS variant suffix (matches localversion.20-pkgname in PKGBUILD)
# This determines the kernel release string: {PV}-{PR}-{suffix}
_cachyos_variant_suffix() {
	local variant=$(_cachyos_pkg_variant)

	if [[ -n ${variant} ]]; then
		echo "cachyos-${variant}"
	else
		echo "cachyos"
	fi
}

_cachyos_distfile_stem() {
	local variant=$(_cachyos_pkg_variant)

	if [[ -n ${variant} ]]; then
		echo "linux-cachyos-${variant}"
	else
		echo "linux-cachyos"
	fi
}

_cachyos_pkgrel() {
	local version=$(_cachyos_binpkg_ver)
	echo "${version##*-}"
}

_cachyos_source_pkg() {
	echo "${MY_P}"
}

_cachyos_binpkg_ver() {
	# 7.3.9 publishes the default package and every variant at pkgrel 1.
	local pr="${CACHYOS_BIN_PR_VARIANT}"
	[[ -z $(_cachyos_pkg_variant) ]] && pr="${CACHYOS_BIN_PR_DEFAULT}"
	echo "${PV}-${pr}"
}

_cachyos_bin_arch() {
	usex eac x86_64 x86_64_v3
}

# Compute distfile name for the binary kernel package
_cachyos_bin_distfile() {
	echo "$(_cachyos_distfile_stem)-$(_cachyos_binpkg_ver)-$(_cachyos_bin_arch).pkg.tar.zst"
}

# Compute distfile name for the binary headers package
_cachyos_headers_distfile() {
	echo "$(_cachyos_distfile_stem)-headers-$(_cachyos_binpkg_ver)-$(_cachyos_bin_arch).pkg.tar.zst"
}

# Set KV_FULL and KV_LOCALVERSION based on USE flags
_cachyos_setup_kv() {
	local suffix=$(_cachyos_variant_suffix)
	KV_LOCALVERSION="-$(_cachyos_pkgrel)-${suffix}"
	KV_FULL="${PV}${KV_LOCALVERSION}"
}

pkg_setup() {
	_cachyos_setup_kv
}

src_unpack() {
	# Unpack the CachyOS kernel source tarball (for modules_prepare)
	unpack "$(_cachyos_source_pkg).tar.gz"

	# Unpack the binary kernel package (pacman .pkg.tar.zst format)
	mkdir -p "${WORKDIR}/binpkg" || die
	tar -C "${WORKDIR}/binpkg" -xf "${DISTDIR}/$(_cachyos_bin_distfile)" || die

	# Unpack the binary headers package
	mkdir -p "${WORKDIR}/headerspkg" || die
	tar -C "${WORKDIR}/headerspkg" -xf "${DISTDIR}/$(_cachyos_headers_distfile)" || die
}

src_prepare() {
	_cachyos_setup_kv

	cd "${WORKDIR}/$(_cachyos_source_pkg)" || die

	# Set localversion files to match the CachyOS binary exactly
	# These determine the kernel release string (uname -r)
	echo "-$(_cachyos_pkgrel)" > localversion.10-pkgrel || die
	echo "-$(_cachyos_variant_suffix)" > localversion.20-pkgname || die

	default
}

src_configure() {
	_cachyos_setup_kv

	# Determine the headers build directory from the binary package
	local headers_build="${WORKDIR}/headerspkg/usr/lib/modules/${KV_FULL}/build"
	# Headers must match the binary exactly; never fall back to another release.
	[[ -d ${headers_build} ]] ||
		die "Cannot find exact-match headers build directory: ${headers_build}"

	# Mirrored lto variants are built with Clang; all others with GCC.
	local cc_config=CONFIG_CC_IS_GCC
	use lto && cc_config=CONFIG_CC_IS_CLANG
	grep -qx "${cc_config}=y" "${headers_build}/.config" ||
		die "Mirrored headers lack ${cc_config}=y; update the USE=lto toolchain mapping"

	# Set up toolchain for modules_prepare
	local HOSTLD="$(tc-getBUILD_LD)"
	if type -P "${HOSTLD}.bfd" &>/dev/null; then
		HOSTLD+=.bfd
	fi
	local LD="$(tc-getLD)"
	if type -P "${LD}.bfd" &>/dev/null; then
		LD+=.bfd
	fi

	# LLVM=1 links host tools with lld, which cannot read GCC LTO objects.
	use lto && filter-lto
	tc-export_build_env
	local makeargs=(
		V=1
		WERROR=0
		HOSTCC="$(tc-getBUILD_CC)"
		HOSTCXX="$(tc-getBUILD_CXX)"
		HOSTLD="${HOSTLD}"
		HOSTAR="$(tc-getBUILD_AR)"
		HOSTCFLAGS="${BUILD_CFLAGS}"
		HOSTLDFLAGS="${BUILD_LDFLAGS}"
		ARCH="$(tc-arch-kernel)"
		O="${WORKDIR}/modprep"
	)

	# For LTO kernels, use Clang toolchain
	if use lto; then
		makeargs+=(
			LLVM=1
			LLVM_IAS=1
			CC=clang
			LD=ld.lld
			AR=llvm-ar
			NM=llvm-nm
			OBJCOPY=llvm-objcopy
			OBJDUMP=llvm-objdump
			READELF=llvm-readelf
			STRIP=llvm-strip
		)
	else
		makeargs+=(
			CROSS_COMPILE=${CHOST}-
			AS="$(tc-getAS)"
			CC="$(tc-getCC)"
			LD="${LD}"
			AR="$(tc-getAR)"
			NM="$(tc-getNM)"
			STRIP="$(tc-getSTRIP)"
			OBJCOPY="$(tc-getOBJCOPY)"
			OBJDUMP="$(tc-getOBJDUMP)"
			READELF="$(tc-getREADELF)"
		)
	fi

	# Copy .config from the binary headers package
	mkdir "${WORKDIR}/modprep" || die
	cp "${headers_build}/.config" "${WORKDIR}/modprep/" || die

	# Run modules_prepare on the source tree to compile build tools
	# for the local system (needed for out-of-tree module building)
	emake -C "${WORKDIR}/$(_cachyos_source_pkg)" "${makeargs[@]}" modules_prepare
}

src_test() {
	_cachyos_setup_kv

	local binpkg_modules="${WORKDIR}/binpkg/usr/lib/modules/${KV_FULL}"
	local headers_build="${WORKDIR}/headerspkg/usr/lib/modules/${KV_FULL}/build"

	kernel-install_test "${KV_FULL}" \
		"${binpkg_modules}/vmlinuz" \
		"${binpkg_modules}" \
		"${headers_build}/.config"
}

src_install() {
	_cachyos_setup_kv

	local rel_kernel_dir="/usr/src/linux-${KV_FULL}"
	local binpkg_modules="${WORKDIR}/binpkg/usr/lib/modules/${KV_FULL}"
	local headers_build="${WORKDIR}/headerspkg/usr/lib/modules/${KV_FULL}/build"

	# --- Install kernel modules from binary package ---
	dodir "/lib/modules/${KV_FULL}"
	# Copy module tree (kernel/, modules.order, modules.builtin, etc.)
	local f
	for f in "${binpkg_modules}"/*; do
		local fname="${f##*/}"
		# Skip build/source symlinks from pacman package
		[[ "${fname}" == "build" || "${fname}" == "source" ]] && continue
		# Skip vmlinuz (installed separately to source tree)
		[[ "${fname}" == "vmlinuz" ]] && continue
		# Skip pkgbase (pacman-specific)
		[[ "${fname}" == "pkgbase" ]] && continue
		cp -a "${f}" "${ED}/lib/modules/${KV_FULL}/" || die
	done

	# Create build/source symlinks (kernel-install_pkg_preinst will fix them)
	dosym "../../../src/linux-${KV_FULL}" "/lib/modules/${KV_FULL}/build"
	dosym "../../../src/linux-${KV_FULL}" "/lib/modules/${KV_FULL}/source"

	# --- Install kernel source tree ---
	dodir "${rel_kernel_dir}"

	# Install exact-match headers before overlaying locally prepared build tools.
	cp -p -R "${headers_build}/." "${ED}${rel_kernel_dir}/" || die

	# Install kernel image at the standard dist-kernel location
	insinto "${rel_kernel_dir}/arch/x86/boot"
	newins "${binpkg_modules}/vmlinuz" bzImage

	# Install System.map and .config from headers package
	insinto "${rel_kernel_dir}"
	doins "${headers_build}/System.map"
	doins "${headers_build}/.config"

	# Install vmlinux from headers (for debugging)
	if [[ -f "${headers_build}/vmlinux" ]]; then
		doins "${headers_build}/vmlinux"
	fi

	# --- Install modprep (prepared build tools for out-of-tree modules) ---
	# Strip build artifacts from modprep, then overlay onto source tree
	find "${WORKDIR}/modprep" -type f '(' \
			-name Makefile -o \
			-name '*.[ao]' -o \
			-name '.*' \
		')' -delete || die
	# Keep upstream Kconfig output; local syncconfig rewrites it for this host.
	rm -rf "${WORKDIR}/modprep/include/config" \
		"${WORKDIR}"/modprep/include/generated/{autoconf.h,compile.h,rustc_cfg} || die
	rm -f "${WORKDIR}/modprep/source" 2>/dev/null
	cp -p -R "${WORKDIR}/modprep/." "${ED}${rel_kernel_dir}/" || die

	# --- Set dist-kernel identification ---
	echo "${CATEGORY}/${PF}:${SLOT}" > "${ED}${rel_kernel_dir}/dist-kernel" || die

	# Update timestamps on all modules
	find "${ED}/lib" -name '*.ko' -o -name '*.ko.zst' -exec touch {} + 2>/dev/null || true

	# Modules were already stripped by CachyOS
	dostrip -x /lib/modules
	# Upstream modules are already compressed; an empty compressor run reads stdin.
	if [[ -n $(find "${ED}/lib/modules/${KV_FULL}" -name '*.ko' -print -quit) ]]; then
		kernel-install_compress_modules
	fi

	if use debug; then
		dostrip -x "${rel_kernel_dir}/vmlinux"
	fi
}

pkg_preinst() {
	_cachyos_setup_kv
	kernel-install_pkg_preinst
}

pkg_postinst() {
	_cachyos_setup_kv
	depmod "${KV_FULL}"
	kernel-install_pkg_postinst

	ewarn ""
	ewarn "${PN} is a pre-built CachyOS kernel redistributed from our GitHub release."
	ewarn "${PN} is *not* supported by the Gentoo Kernel Project in any way."
	ewarn "Report ebuild and kernel problems to https://github.com/Szowisz/CachyOS-kernels."
	ewarn "Report kernel problems to the CachyOS project, if you sure it's due to upstream."
	ewarn "Do *not* open bugs in Gentoo's bugzilla. Thank you."
	ewarn ""
	if use eac; then
		ewarn "USE=eac is the official Easy Anti-Cheat build (baseline x86-64, not v3)."
	else
		ewarn "This kernel is built for x86-64-v3 (requires AVX2)."
		ewarn "If your CPU does not support x86-64-v3, use sys-kernel/cachyos-kernel instead."
	fi
	ewarn ""
}

pkg_postrm() {
	_cachyos_setup_kv
	kernel-install_pkg_postrm
}
