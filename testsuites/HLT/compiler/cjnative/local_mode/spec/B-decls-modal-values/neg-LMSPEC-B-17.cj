/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan capture

// neg-LMSPEC-B-17: A nested function's local! default capturing an outer function's local! parameter is rejected
// Intent: Pin that the default-value capture ban also applies across frames — a nested function's local! optional default must not capture an outer function's local!-mode parameter — so inner(c!: C @ local! = v) inside outer(v: C @ local!) fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: C with a local! ctor, outer(v: C @ local!) declaring func inner(c!: C @ local! = v).
//   2. Trigger: let r = inner() with the default taken.
//   3. Assert: compile must fail, scan "capture" — the capture ban fires regardless of frame.

class C {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}

func outer(v: C @ local!) {
    func inner(c!: C @ local! = v): Int64 {
        exclave { c.v }
    }
    let r = inner()
    println(r)
}

main(): Int64 { 0 }
