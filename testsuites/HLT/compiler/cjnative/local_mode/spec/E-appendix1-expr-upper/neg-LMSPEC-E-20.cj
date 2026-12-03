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
// ASSERT: scan PASS-E20-A
// ASSERT: scan-not FAIL

// neg-LMSPEC-E-20: A match selector tuple literal built from external local! elements is accepted with degraded bindings
// Intent: Pin that the selector-position tuple literal (p, p) built from external local! elements compiles, that the tuple-pattern bindings accept the elements (degraded to local? per the binding rules), and that reading the Copyable Int64 field through the binding returns successfully. A compiler that rejects the external-element selector literal turns this case red.
// Steps:
//   1. Declare: probe(p: C @ local!) matching ((p, p)) { case (a, b) => return a.v }.
//   2. Trigger: probe(C() @ local!) from main; the local! constructor sets v = 7.
//   3. Assert: RUN prints PASS-E20-A and probe returns 7 (a.v read through the binding).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Int64 {
    match ((p, p)) {
        case (a, b) => return a.v
    }
}

main(): Int64 {
    let r = probe(C() @ local!)
    if (r == 7) {
        println("PASS-E20-A")
        return 0
    }
    println("FAIL-E20-A v=${r}")
    return 1
}
