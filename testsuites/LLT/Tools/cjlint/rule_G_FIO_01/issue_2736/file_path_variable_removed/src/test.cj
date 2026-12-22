// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

internal import std.fs.{Path, File, OpenMode, remove}

main() {
    let path = Path("tmp.txt")
    let f = File(path, OpenMode.Append)
    f.close()
    remove(path)
}
