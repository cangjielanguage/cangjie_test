# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Generate ordinary CHIR whose verification needs over one million tables."""
from pathlib import Path

common = Path('common')
common.mkdir(exist_ok=True)
with (common / 'package.cj').open('w', encoding='utf-8') as output:
    output.write('package largeroundtrip\n')
    for index in range(2000):
        output.write(f'''public class Item{index} {{
    public let first: Int64
    public let second: Int64
    public init(first: Int64, second: Int64) {{
        this.first = first
        this.second = second
    }}
    public func sum(): Int64 {{ first + second }}
    public func difference(): Int64 {{ first - second }}
}}
''')
