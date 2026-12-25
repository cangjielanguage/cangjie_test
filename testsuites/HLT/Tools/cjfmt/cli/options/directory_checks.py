# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
from pathlib import Path
import subprocess
import sys


def link_directory(link, target):
    if os.name == "nt":
        subprocess.run(["cmd", "/c", "mklink", "/J", str(link), str(target.absolute())], check=True)
    else:
        link.symlink_to(target.absolute(), target_is_directory=True)


source = Path("src")
outside = Path("outside")
output = Path("out", "src")
original = Path("cli_main_input.cj").read_bytes()
case = sys.argv[1]
deep = source.joinpath(*(["d"] * 128))
if case == "check":
    assert not (outside / "src").exists()
    assert not (outside / "nested").exists()
    assert (outside / "other.cj").read_bytes() == original
    assert (outside / "main.cj").read_bytes() == original
elif case == "check_depth":
    assert (deep / "deep.cj").read_text() == Path("cli_main_expected.cj").read_text()
elif case == "check_permissions":
    Path("parent").chmod(0o700)
    output.parent.chmod(0o700)
    target = output / "sub" / "main.cj"
    target.chmod(0o600)
    assert target.read_text() == Path("cli_main_expected.cj").read_text()
    assert Path("parent", source, "sub", "main.cj").read_bytes() == original
elif case == "check_output":
    assert sorted(p.relative_to(output).as_posix() for p in output.rglob("*")) == ["sub", "sub/main.cj"]
    assert (output / "sub" / "main.cj").read_text() == Path("cli_main_expected.cj").read_text()
    assert (source / "sub" / "main.cj").read_bytes() == original
    if os.name != "nt":
        (source / "loop").symlink_to(".", target_is_directory=True)
        (source / "broken.cj").symlink_to("missing")
else:
    (source / "sub").mkdir(parents=True)
    (source / "sub" / "main.cj").write_bytes(original)
    outside.mkdir()
    (outside / "other.cj").write_bytes(original)
    (outside / "main.cj").write_bytes(original)
    if case == "input":
        link_directory(source / "external", outside)
        link_directory(source / "alias", source / "sub")
        if os.name != "nt":
            (source / "file.cj").symlink_to((outside / "main.cj").absolute())
            os.mkfifo(source / "pipe.cj")
    elif case == "hardlink":
        os.link(outside / "other.cj", source / "hard.cj")
    elif case == "parent":
        (source / "sub" / "nested").mkdir()
        (source / "sub" / "nested" / "main.cj").write_bytes(original)
        output.mkdir(parents=True)
        link_directory(output / "sub", outside)
    elif case == "target":
        (output / "sub").mkdir(parents=True)
        os.link(outside / "main.cj", output / "sub" / "main.cj")
        if os.name != "nt":
            (source / "other.cj").write_bytes(original)
            (output / "other.cj").symlink_to((outside / "other.cj").absolute())
    elif case == "root":
        (outside / "sub").mkdir()
        link_directory(Path("alias"), outside)
    elif case in ("traverse", "write_only"):
        Path("parent").mkdir()
        source.rename(Path("parent", source))
        (output / "sub").mkdir(parents=True)
        target = output / "sub" / "main.cj"
        target.write_bytes(b"x" * 1024)
        if case == "traverse":
            Path("parent").chmod(0o100)
            output.parent.chmod(0o300)
        else:
            target.chmod(0o200)
    elif case in ("depth", "boundary"):
        if case == "depth":
            deep = deep / "d"
        deep.mkdir(parents=True)
        (deep / "deep.cj").write_bytes(original)
    else:
        raise ValueError(case)
