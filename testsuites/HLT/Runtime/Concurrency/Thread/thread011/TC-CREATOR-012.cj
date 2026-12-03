/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-012 exception type matrix: custom Exception subclass and builtin IllegalArgumentException
// the custom subclass constructor is a managed frame at stack top (construction-time capture semantics)
// with optimization off: the lambda crash frames follow the init frame; with O2 optimization on the init frame alone survives while the lambda frames collapse; the Error family cannot be user-inherited, that arm is excluded by the language
// ASSERT: regex An exception has occurred
// ASSERT: regex at creator::MyEx::init\(\)\(.*TC-CREATOR-012\.cj:27\)
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-012\.cj:32\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-012\.cj:31\)
// (not O2) ASSERT: regex at creator::main::lambda\.1\(\)\(.*TC-CREATOR-012\.cj:36\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-012\.cj:35\)
// ASSERT: scan IllegalArgumentException

package creator

class MyEx <: Exception {
    init() { super("t11-18x") }
}

main(): Int64 {
    let f1 = spawn {
        throw MyEx()
    }
    try { f1.get() } catch (e: Exception) {}
    let f2 = spawn {
        throw IllegalArgumentException("t11-18b")
    }
    try { f2.get() } catch (e: Exception) {}
    return 0
}
