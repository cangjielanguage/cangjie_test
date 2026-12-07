/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local? variable

// neg-LMSPEC-B-15: A @ ~local nested function capturing a local? variable is rejected
// Intent: Pin that a function object's mode is its capture mode — a @ ~local nested function (explicit descriptor) must not capture a local?-mode variable, so f2 referencing x: C @ local? fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: g() holding x: C @ local? and @ ~local func f2() referencing x through use(c: C @ local?).
//   2. Trigger: the capture inside f2, compiled.
//   3. Assert: compile must fail, scan "cannot capture @local? variable".

class C { var v: Int64 = 0 }

func use(c: C @ local?): Int64 { c.v }

func g() {
    let x: C @ local? = C()
    @ ~local func f2() {
        let _ = use(x)
    }
    f2()
}

main(): Int64 { g(); 0 }
