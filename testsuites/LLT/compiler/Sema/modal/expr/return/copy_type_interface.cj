// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output
struct F <: ToString & Copyable {
    init() {}
    public func toString() {
        "F"
    }
    public exclave func toString(this @local?): String @local! {
        "F"
    }
}
func foo(): ToString @local! {
    F()
}

main(): Int64 {
    if (foo().toString().size != 1) { return 1 }
    0
}