// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -Woff unused -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class Box<T> {
    let f: T
    init(f: T) { this.f = f }
}

func make(b: Bool): Box<() -> Int32> {
    Box({ => if (b) { 1 } else { 2 } })
}

main() {
    println(make(true).f())
    println(make(false).f())
}

/* SCAN
1
2
*/
