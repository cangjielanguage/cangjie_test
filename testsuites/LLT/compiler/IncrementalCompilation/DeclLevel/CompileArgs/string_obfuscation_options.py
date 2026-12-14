# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

from pathlib import Path
import sys

has_plaintext = b"SECRET_STR_12345" in Path(sys.argv[1]).read_bytes()
if has_plaintext != (sys.argv[2] == "plain"):
    raise SystemExit("unexpected string obfuscation state")
