// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

internal import std.fs.{FSException, File, OpenMode}

main() {
    try {
        println(FSException())
        let f = File("tmp.txt", OpenMode.Append)
        f.close()
    } catch (e: Exception) {
        println(e)
    }
}
