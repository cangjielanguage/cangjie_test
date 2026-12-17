# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def run(*args, success=True):
    result = subprocess.run([sys.argv[1], *args], cwd=project, env=env, timeout=90,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    assert (result.returncode == 0) == success, (args, result.stdout)
    return result.stdout


with tempfile.TemporaryDirectory(dir=".") as tmp:
    root = Path(tmp).resolve()
    home = root / "home"
    home.mkdir()
    for i, (fixture, setting) in enumerate([
        ("case01", "."),
        ("case01", None),
        ("case01", "inside"),
        ("case01", "../outside"),
        ("case01", (root / "absolute").as_posix()),
        ("workspace01", "${LLT_SCRIPT_DIR}"),
    ]):
        project = root / f"project{i}"
        shutil.copytree(fixture, project)
        if setting is None:
            setting = project.as_posix()
        base = root / "workspace-out" if fixture == "workspace01" else (project / setting).resolve()
        env = dict(os.environ, HOME=str(home), USERPROFILE=str(home), LLT_SCRIPT_DIR=base.as_posix())
        manifest = project / "cjpm.toml"
        old = "newDir" if fixture == "workspace01" else "./temp_script"
        manifest.write_text(manifest.read_text().replace(old, setting))
        cache = base / "build-script-cache"
        note = base / "debug" / "user.txt"
        note.parent.mkdir(parents=True)
        note.write_bytes(b"keep")
        run("clean", "--skip-script")
        assert note.read_bytes() == b"keep" and not cache.exists()
        run("build")
        run("build", "-g")
        assert (cache / "release").is_dir() and (cache / "debug").is_dir()
        run("clean", "-g", "--skip-script")
        assert not (cache / "debug").exists() and (cache / "release").is_dir()
        assert note.read_bytes() == b"keep"
        run("clean")
        assert not cache.exists() and note.read_bytes() == b"keep"
        run("build")
        run("clean", "--skip-script")
        assert not cache.exists() and note.read_bytes() == b"keep"
        assert not (project / "target").exists()

    if os.name != "nt":
        saved = root / "saved"
        saved.mkdir()
        cache.symlink_to(saved, target_is_directory=True)
        assert "redirected script cache" in run("clean", "--skip-script", success=False)
        assert saved.is_dir() and cache.is_symlink()
