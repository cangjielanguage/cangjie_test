// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

func add(a: Int64, b: Int64,) {
    a + b
}

class Box {
    Box(let v: Int64,) {}
}

class Holder {
    init(x: Int64,) {}
}

foreign func abs(x: Int32,): Int32

foreign func printf(fmt: CString, ...): Int32

foreign func dprintf(
    fd: Int32,
    fmt: CString, /* extra */ ...
): Int32

foreign func fixed(
    x: Int32,
    y: Int32,
): Int32

foreign {
    func puts(s: CString,): Int32
    func f(x: Int64, ...): Int64
    func logMessage(
        level: Int32,
        fmt: CString, ...
    ): Int32
}
