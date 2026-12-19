#!/usr/bin/env python3
"""Check source archive selection independently of the Gentoo revision."""

import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'sys-kernel/cachyos-sources/script'))
import update_ebuild as updater


version = '7.3.9-r1'
tagrel = updater.source_tagrel('_tagrel=1\npkgrel=2\n', version)
assert tagrel == '1'
for invalid in ('pkgrel=2', '_tagrel=0\npkgrel=2', '_tagrel=1\npkgrel=1'):
    try:
        updater.source_tagrel(invalid, version)
    except ValueError:
        continue
    raise AssertionError(invalid)

with TemporaryDirectory() as tmp, patch.object(updater, 'get_zfs_commit', return_value=None):
    template = Path(tmp) / 'cachyos-sources-7.3.9.ebuild'
    template.write_text('CACHYOS_PR="$(( ${PR#r} + 1 ))"\nK_GENPATCHES_VER="11"\n'
                        'KERNEL_URI="cachyos-${CKV}-${CACHYOS_PR}.tar.gz"\n')
    first = updater.copy_and_update_ebuild(template, version, tmp, tagrel)
    assert 'CACHYOS_TAGREL="1"' in first.read_text()
    assert 'cachyos-${CKV}-${CACHYOS_TAGREL}.tar.gz' in first.read_text()
    assert 'K_GENPATCHES_VER="11"' in first.read_text()
    second = updater.copy_and_update_ebuild(first, '7.3.9-r2', tmp, '2')
    assert 'CACHYOS_TAGREL="2"' in second.read_text()
