# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
from pathlib import Path
import subprocess
import sys
import unittest


class CleanFailure(unittest.TestCase):
    @unittest.skipIf(os.name == "posix" and os.geteuid() == 0, "root bypasses directory permissions")
    def test_delete_failure(self):
        project = Path(__file__).resolve().parent
        base = project / "out"
        cache = base / "build-script-cache"
        cache.mkdir(parents=True)
        data = cache / "output"
        data.write_text("generated")
        if os.name == "nt":
            handle = data.open()
            self.addCleanup(handle.close)
        else:
            base.chmod(0o555)
            self.addCleanup(base.chmod, 0o755)
        result = subprocess.run([cjpm, "clean"], cwd=project, text=True, timeout=60,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertIn("failed to delete the", result.stdout)
        self.assertIn("build-script-cache", result.stdout)
        self.assertTrue(cache.is_dir())


if __name__ == "__main__":
    cjpm = sys.argv.pop()
    unittest.main()
