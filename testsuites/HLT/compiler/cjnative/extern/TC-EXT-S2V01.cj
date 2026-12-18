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
// ASSERT: scan get;set;cnt:1;

// TC-EXT-S2V01: seat-2 variant -- the as index shape double-evaluates the dynamic index
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared) + ARCH 4.3.1 (the mapExpr
//   stamp must survive the string-interpolation desugar); seat 2 (issues/extern/2) canonical face.
// Intent: Asserts the correct behavior (the shared-index contract): the compound
//   assignment traces get;set;cnt:2; -- the index side effects run TWICE and the
//   getter/setter see different handles -- while the shared-index contract
//   promises get;set;cnt:1; Failure signal: while the mapExpr-stamp bug (issues/extern/2) is present the
//   index double-evaluates (the doubled counter signature) and this case
//   stays RED; it turns green once the fix lands -- then keep as a
//   regression guard.
// Steps:
//   1. Declare: a counting/logging runtime (getter/setter log payloads, the
//      index side-effect counter increments per evaluation).
//   2. Trigger: compound assignment on a dynamic subscript whose index
//      expression goes through the as rewrite.
//   3. Assert: the printed trace contains the doubled counter signature.
// 
var glog: String = ""
var cnt: Int64 = 0
var m: Int64 = 0

open class K {}

class KS <: K {}

func mk(): KS {
    cnt += 1
    return KS()
}

class O {
    operator func [](o: ?K): Int64 {
        glog = glog + "get;"
        return m
    }
    operator func [](o: ?K, value!: Int64): Unit {
        glog = glog + "set;"
        m = value
    }
}

main(): Int64 {
    let o = O()
    o[mk() as K] += 5
    println(glog + "cnt:" + cnt.toString() + ";")
    0
}
