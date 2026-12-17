# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check the acquire/hook/release sequence generated for integer match."""
import pathlib
import re
import sys

phase = next(pathlib.Path(sys.argv[1]).glob('*Sanitizer_Coverage.chirtxt'))
dump = phase.read_text()
start = dump.index('srcCodeIdentifier: main,')
body = dump[start:dump.index('\n}\n', start)]
acquires = re.findall(r'(%\d+): .* = Intrinsic\(acquireRawData<[^>]+>, (%\d+)\)', body)
assert acquires, 'integer match did not generate a raw data acquisition'
for pointer, array in acquires:
    acquire = body.index(f'{pointer}:')
    hook = body.index('__sanitizer_cov_trace_switch', acquire)
    release = re.search(rf'Intrinsic\(releaseRawData(?:<[^>]+>)?, {array}, {pointer}\)', body[hook:])
    assert release, f'{array}/{pointer} not released after switch hook'
assert body.count('Intrinsic(releaseRawData') == len(acquires)
