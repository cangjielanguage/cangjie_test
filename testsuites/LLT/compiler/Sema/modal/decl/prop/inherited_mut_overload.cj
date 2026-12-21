// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface Readable { prop p: Int64 }
interface Writable { mut prop p: Int64 @local! }

class C <: Readable & Writable {
    private var value: Int64 = 0
    init() {}
    exclave init(this @local!) {}
    public prop p: Int64 { get() { 1 } }
    public mut prop p: Int64 @local! {
        get() { value }
        set(v) { value = v }
    }
}

main(): Int64 {
    let reader: Readable = C()
    let writer: Writable @local! = C()
    writer.p = 42
    if (reader.p != 1 || writer.p != 42) { return 1 }
    0
}
