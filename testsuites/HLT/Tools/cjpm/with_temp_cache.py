# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import subprocess
import sys
import tempfile


if __name__ == "__main__":
    # Keep deeply nested registry packages outside the long Windows test workspace.
    with tempfile.TemporaryDirectory() as cache:
        os.environ["CJPM_TEST_CACHE"] = cache
        sys.exit(subprocess.call(sys.argv[1:]))
