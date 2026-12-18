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
// ASSERT: scan get:1;set:1;cnt:1;s1:25;s2:30

// TC-EXT-S2V06: seat-2 variant -- the optbox index shape double-evaluates the dynamic index
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared) + ARCH 4.3.1 (the mapExpr
//   stamp must survive the Option-boxing desugar (AddOptionBox)); seat 2 (issues/extern/2) canonical face.
// Intent: Asserts the correct behavior (the shared-index contract): the compound
//   assignment traces get:2;set:1;cnt:2;s1:35;s2:30 -- the index side effects run TWICE and the
//   getter/setter see different handles -- while the shared-index contract
//   promises get:1;set:1;cnt:1;s1:25;s2:30 Failure signal: while the mapExpr-stamp bug (issues/extern/2) is present the
//   index double-evaluates (the doubled counter signature) and this case
//   stays RED; it turns green once the fix lands -- then keep as a
//   regression guard.
// Steps:
//   1. Declare: a counting/logging runtime (getter/setter log payloads, the
//      index side-effect counter increments per evaluation).
//   2. Trigger: compound assignment on a dynamic subscript whose index
//      expression goes through the optbox rewrite.
//   3. Assert: the printed trace contains the doubled counter signature.
// 
// Spec lang-spec-4-expression.md §复合赋值表达式: in `a op= b`, `a` (index included) is
// evaluated ONCE. NO `??` anywhere: the Int64 index nidxI() is implicitly boxed to
// Option<Int64> by the after-sema AutoBoxing desugar (TryOptionBox wraps the setter's
// stamped index arg in Some(...) with no mapExpr propagation), burying the mapExpr stamp
// the same way the ?? coalescing desugar does. Correct trace: get:1;set:1;cnt:1;s1:25;s2:30
var glog: String = ""
var cnt: Int64 = 0
var store: Array<Int64> = [10, 20, 30]

func nidxI(): Int64 {
    cnt += 1
    if (cnt == 1) { return 1 }
    return 2
}

class D {
    operator func [](i: Option<Int64>): Int64 {
        glog = glog + "get:" + i.getOrThrow().toString() + ";"
        return store[i.getOrThrow()]
    }
    operator func [](i: Option<Int64>, value!: Int64): Unit {
        glog = glog + "set:" + i.getOrThrow().toString() + ";"
        store[i.getOrThrow()] = value
    }
}

main(): Int64 {
    let d = D()
    d[nidxI()] += 5
    println(glog + "cnt:" + cnt.toString() + ";s1:" + store[1].toString() + ";s2:" + store[2].toString())
    0
}
