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
// ASSERT: scan get:k1;set:k1;cnt:1;

// TC-EXT-S2V04: seat-2 variant -- the interpolation index shape double-evaluates the dynamic index
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared) + ARCH 4.3.1 (the mapExpr
//   stamp must survive the string-interpolation desugar); seat 2 (issues/extern/2) canonical face.
// Intent: Asserts the correct behavior (the shared-index contract): the compound
//   assignment traces get:k2;set:k1;cnt:2; -- the index side effects run TWICE and the
//   getter/setter see different handles -- while the shared-index contract
//   promises get:k1;set:k1;cnt:1; Failure signal: while the mapExpr-stamp bug (issues/extern/2) is present the
//   index double-evaluates (the doubled counter signature) and this case
//   stays RED; it turns green once the fix lands -- then keep as a
//   regression guard.
// Steps:
//   1. Declare: a counting/logging runtime (getter/setter log payloads, the
//      index side-effect counter increments per evaluation).
//   2. Trigger: compound assignment on a dynamic subscript whose index
//      expression goes through the interpolation rewrite.
//   3. Assert: the printed trace contains the doubled counter signature.
// 
// Spec lang-spec-4-expression.md (assignment-expression section): in `a op= b`, `a` (here the whole
// subscript c["k${tag()}"], index included) is evaluated ONCE — side effects once.
// tag() counts; correct: cnt:1 and getter/setter see the SAME key k1.
var glog: String = ""
var cnt: Int64 = 0
var m: Int64 = 0

func tag(): Int64 {
    cnt += 1
    return cnt
}

class C {
    operator func [](s: String): Int64 {
        glog = glog + "get:" + s + ";"
        return m
    }
    operator func [](s: String, value!: Int64): Unit {
        glog = glog + "set:" + s + ";"
        m = value
    }
}

main(): Int64 {
    let c = C()
    c["k${tag()}"] += 5
    println(glog + "cnt:" + cnt.toString() + ";")
    0
}
