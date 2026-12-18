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

// TC-EXT-S2V02: seat-2 variant -- the coalescing index shape double-evaluates the dynamic index
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared) + ARCH 4.3.1 (the mapExpr
//   stamp must survive the after-sema ?? desugar (Coalescing.cpp)); seat 2 (issues/extern/2) canonical face.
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
//      expression goes through the coalescing rewrite.
//   3. Assert: the printed trace contains the doubled counter signature.
// 
// Spec lang-spec-4-expression.md (assignment-expression section): in `a op= b`, `a` (here the whole
// subscript c[nidx() ?? 0], index included) is evaluated ONCE — side effects once.
// nidx() is stateful; a second evaluation flips the getter/setter indices.
// Correct trace: get:1;set:1;cnt:1;s1:25;s2:30
var glog: String = ""
var cnt: Int64 = 0
var store: Array<Int64> = [10, 20, 30]

func nidx(): Option<Int64> {
    cnt += 1
    if (cnt == 1) {
        return Some(1)
    }
    return Some(2)
}

class C {
    operator func [](i: Int64): Int64 {
        glog = glog + "get:" + i.toString() + ";"
        return store[i]
    }
    operator func [](i: Int64, value!: Int64): Unit {
        glog = glog + "set:" + i.toString() + ";"
        store[i] = value
    }
}

main(): Int64 {
    let c = C()
    c[nidx() ?? 0] += 5
    println(glog + "cnt:" + cnt.toString() + ";s1:" + store[1].toString() + ";s2:" + store[2].toString())
    0
}
