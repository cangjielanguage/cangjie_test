# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check the initialized switch table consumed by the coverage hook."""
import pathlib
import re
import sys

phase = next(pathlib.Path(sys.argv[1]).glob('*Sanitizer_Coverage.chirtxt'))
dump = phase.read_text()
start = dump.index('srcCodeIdentifier: main,')
body = dump[start:dump.index('\n}\n', start)]
constants = dict(re.findall(r'(%\d+): UInt64 = Constant\((\d+)u\)', body))
init = re.search(r'RawArrayLiteralInit\((%\d+), ([^)]*)\)', body)
assert init, 'switch table is allocated without initialization'
array, entries = init.groups()
values = [int(constants[value.strip()]) for value in entries.split(',')]
assert values[:2] == [3, 64], values
assert sorted(values[2:]) == [1, 7, 23], values
assert body.index(f'{array}:') < init.start() < body.index('__sanitizer_cov_trace_switch')
