# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Adding comparison tracing must preserve coverage slots and use bounded lengths."""
import pathlib
import re
import sys

pattern = re.compile(r"slots=(\d+) comparisons=(\d+) errors=(\d+)")
baseline = pattern.fullmatch(pathlib.Path(sys.argv[1]).read_text().strip())
traced = pattern.fullmatch(pathlib.Path(sys.argv[2]).read_text().strip())
assert baseline and traced, "missing runtime coverage summary"
base_slots, base_calls, base_errors = map(int, baseline.groups())
trace_slots, trace_calls, trace_errors = map(int, traced.groups())
assert base_slots > 0 and base_slots == trace_slots, (base_slots, trace_slots)
assert base_calls == 0 and trace_calls == 8, (base_calls, trace_calls)
assert base_errors == trace_errors == 0, (base_errors, trace_errors)
