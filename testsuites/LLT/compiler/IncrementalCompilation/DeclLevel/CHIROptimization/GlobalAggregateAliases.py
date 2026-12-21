# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

from pathlib import Path
import subprocess
import sys
import tempfile


def run(command, directory):
    result = subprocess.run(
        command, cwd=str(directory), stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, universal_newlines=True, timeout=120)
    if result.returncode != 0:
        raise AssertionError("{} exited {}:\n{}".format(command, result.returncode, result.stdout))
    return result.stdout


source = Path(sys.argv[1]).read_text()
compiler = sys.argv[2:]
configurations = [(optimization, jobs, []) for optimization in ("-O2", "-Os") for jobs in ("-j1", "-j4")]
# Exercise range propagation independently of constant propagation as well.
configurations.append(("-O2", "-j1", ["--fno-chir-constant-propagation"]))
for optimization, jobs, extra in configurations:
    with tempfile.TemporaryDirectory(prefix="global_aliases_", dir=".") as work:
        directory = Path(work).resolve()
        main = directory / "main.cj"
        output = directory / "main.out"
        fresh = directory / "fresh.out"
        options = compiler + [optimization, jobs, "-Woff", "all", "main.cj"] + extra
        incremental = options + ["--experimental", "--incremental-compile", "-o", str(output)]

        # Change only the root initializer; each following build must agree
        # with a full compilation, including builds that reuse the cache unchanged.
        for value in (1, 5, 9):
            main.write_text(source.replace("= (1, 2)", "= ({}, 2)".format(value)))
            expected = "\n".join(str(value) for _ in range(5)) + "\n{}\n".format(value * 2)
            run(options + ["-o", str(fresh)], directory)
            assert run([str(fresh)], directory) == expected
            for phase in ("edited", "unchanged"):
                run(incremental, directory)
                actual = run([str(output)], directory)
                if actual != expected:
                    raise AssertionError(
                        "{} {} {} {} (root={}): expected {!r}, got {!r}".format(
                            optimization, jobs, extra, phase, value, expected, actual))
                if phase == "unchanged":
                    logs = (directory / ".cached").glob("*.log")
                    if not any("incremental compile result kind: no change" in log.read_text() for log in logs):
                        raise AssertionError("unchanged build did not reuse the incremental cache")
        print("PASS: {} {} {}".format(optimization, jobs, " ".join(extra)), flush=True)
