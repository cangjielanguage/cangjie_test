// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
30
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
30
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
30
*/

public class LocalObj {
    public var v: Int64
    public exclave init(this @ local!, v: Int64) { this.v = v }
}

public class Maker {
    public exclave static func mk(x: Int64): LocalObj @ local! {
        return LocalObj(x) @ local!
    }
    public exclave func mkInst(x: Int64): LocalObj @ local! {
        return LocalObj(x) @ local!
    }
}

func run(): Int64 {
    let f1 = Maker.mk
    let f2 = Maker().mkInst
    let a = f1(10)
    let b = f2(20)
    return a.v + b.v
}

main() {
    println(run())
}
