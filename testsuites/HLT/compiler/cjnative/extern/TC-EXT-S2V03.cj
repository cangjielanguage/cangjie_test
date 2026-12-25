/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan get:k1;set:k1;cnt:1;r:A0v

// TC-EXT-S2V03: seat-2 variant -- the interp index shape double-evaluates the dynamic index
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared) + ARCH 4.3.1 (the mapExpr
//   stamp must survive the string-interpolation desugar); seat 2 (issues/extern/2) canonical face.
// Intent: Asserts the correct behavior (the shared-index contract): the compound
//   assignment traces get:k2;set:k1;cnt:2;r:A0v -- the index side effects run TWICE and the
//   getter/setter see different handles -- while the shared-index contract
//   promises get:k1;set:k1;cnt:1;r:A0v Failure signal: while the mapExpr-stamp bug (issues/extern/2) is present the
//   index double-evaluates (the doubled counter signature) and this case
//   stays RED; it turns green once the fix lands -- then keep as a
//   regression guard.
// Steps:
//   1. Declare: a counting/logging runtime (getter/setter log payloads, the
//      index side-effect counter increments per evaluation).
//   2. Trigger: compound assignment on a dynamic subscript whose index
//      expression goes through the interp rewrite.
//   3. Assert: the printed trace contains the doubled counter signature.
// 
// Same mapExpr-stamp burial as the ?? coalescing finding, but via the string-interpolation
// after-sema desugar: DesugarStrInterpolationExpr sets desugarExpr=Block on the index node
// without propagating mapExpr, so the getter's clone re-evaluates the interpolation.
// NO `??` in this probe. Correct trace: get:k1;set:k1;cnt:1;r:A0v
var glog: String = ""
var cnt: Int64 = 0
var store: Array<String> = ["A0", "A1", "A2"]

func nstr(): String {
    cnt += 1
    if (cnt == 1) { return "1" }
    return "2"
}

class S {
    operator func [](k: String): String {
        glog = glog + "get:" + k + ";"
        return store[0]
    }
    operator func [](k: String, value!: String): Unit {
        glog = glog + "set:" + k + ";"
        store[0] = value
    }
}

main(): Int64 {
    let s = S()
    s["k${nstr()}"] += "v"
    println(glog + "cnt:" + cnt.toString() + ";r:" + store[0])
    0
}
