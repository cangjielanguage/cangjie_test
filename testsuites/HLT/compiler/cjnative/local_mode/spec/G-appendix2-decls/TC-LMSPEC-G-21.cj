/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan LMSPEC-G-21-PASS ok

// TC-LMSPEC-G-21: A finalizer this mode specifier is a supermode of the constructor set
// Intent: A finalizer's this mode specifier must be a supermode of all instance mode specifiers across the object's init constructors: a this @local? finalizer fits a {@~local, @local!} constructor set, an omitted (~local) finalizer fits a ~local constructor, and the finalizer body reads this at the declared mode. A regression that rejects either legal declaration turns this case red.
// Steps:
//   1. Declare: the finalizer this-mode supermode rule; the body declares two finalizers and instantiates both classes.
//   2. Trigger: C21a { init(); init(this @ local!) { exclave { } }; ~init(this @ local?) { let _ = this.v } } (v = 42); C21b { init(); ~init() { } }; a: C21a @ local! = C21a() @ local!; b = C21b().
//   3. Assert: the run prints LMSPEC-G-21-PASS ok.

class C21a {
    var v: Int64 = 42
    init() { }
    init(this @ local!) { exclave { } }
    ~init(this @ local?) {
        let _ = this.v
    }
}

class C21b {
    init() { }
    ~init() {
    }
}

main(): Int64 {
    let a: C21a @ local! = C21a() @ local!
    let b = C21b()
    println("LMSPEC-G-21-PASS ok")
    0
}
