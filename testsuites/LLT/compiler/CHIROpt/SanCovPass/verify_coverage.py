# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

#!/usr/bin/env python3
"""Verify that every raw data pointer used by main's comparison hooks is released."""
import pathlib
import re
import sys
from collections import Counter

phase = next(pathlib.Path(sys.argv[1]).glob('*Sanitizer_Coverage.chirtxt'))
dump = phase.read_text()
start = dump.index('srcCodeIdentifier: main,')
body = dump[start:dump.index('\n}\n', start)]
acquires = re.findall(r'(%\d+): .* = Intrinsic\(acquireRawData<.*>, (%\d+)\)', body)
releases = re.findall(r'Intrinsic\(releaseRawData(?:<.*>)?, (%\d+), (%\d+)\)', body)
assert acquires, 'comparison did not acquire raw data'
expected = Counter((array, pointer) for pointer, array in acquires)
assert Counter(releases) == expected, f'acquire/release pairs differ: {expected}/{releases}'
for pointer, array in acquires:
    acquire = re.search(rf'{pointer}: .* = Intrinsic\(acquireRawData<.*>, {array}\)', body)
    release = re.search(rf'Intrinsic\(releaseRawData(?:<.*>)?, {array}, {pointer}\)', body)
    assert acquire.end() < release.start(), f'{pointer} released before acquisition'
