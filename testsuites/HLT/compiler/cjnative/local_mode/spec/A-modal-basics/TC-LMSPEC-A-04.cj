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
// ASSERT: scan LMSPEC-A-04-PASS
// ASSERT: scan-not LMSPEC-A-04-FAIL

// TC-LMSPEC-A-04: Modal types on declaration positions — global var ~local only, local let in three modes, var reassignment, static let ~local, generic container with a modal annotation
// Intent: Pin that a top-level variable accepts only the ~local mode, that local let binds all three mode spellings and var reassignment works, that a static let accepts ~local, and that a generic type instance HashMap<Int, String> @ ~local is legal; any position rejected or any read-back mismatch turns the case red.
// Steps:
//   1. Declare: top-level GLOBAL_STR: String @ ~local, static Holder.y, and function-local bindings; assertion by equality over every value (compiling alone proves nothing).
//   2. Trigger: let a: String @ ~local = "tilde", b: String @ local? = "quest", c: String @ local! = "bang", var v @ ~local reassigned "var2", GLOBAL_STR reassigned "g2", HashMap<Int, String> @ ~local and an unlabeled HashMap both constructed.
//   3. Assert: scan LMSPEC-A-04-PASS; scan-not LMSPEC-A-04-FAIL — a/b/c equal their literals, v=="var2", GLOBAL_STR=="g2", Holder.y=="hello", both maps size 0.

import std.collection.*

var GLOBAL_STR: String @ ~local = "g"

class Holder {
    static let y: String @ ~local = "hello"
}

func f() {
    let a: String @ ~local = "tilde"
    let b: String @ local? = "quest"
    let c: String @ local! = "bang"
    var v: String @ ~local = "var"
    let hmap: HashMap<Int, String> @ ~local = HashMap()
    let hmap2: HashMap<Int, String> = HashMap()
    GLOBAL_STR = "g2"
    v = "var2"
    var ok = a == "tilde" && b == "quest" && c == "bang" && v == "var2"
    ok = ok && GLOBAL_STR == "g2" && Holder.y == "hello" && hmap.size == 0 && hmap2.size == 0
    if (ok) {
        println("LMSPEC-A-04-PASS")
    } else {
        println("LMSPEC-A-04-FAIL")
    }
}
main(): Int64 { f(); 0 }
