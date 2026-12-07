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
// TC-CREATOR-031 spawn inside a function-typed member variable (lambda stored in a member, invoked via the member)
// three shapes: class member initializer lambda / top-level global variable initializer lambda / main local variable initializer lambda
// creator frames = R::lambda.0 / g::lambda.0 / main::lambda.0; the three initializer lambdas are not inlined with O2 optimization on, the creator frame survives with optimization off and on
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::R::lambda\.0::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:29\)
// ASSERT: regex at creator::R::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:28\)
// (not O2) ASSERT: regex at creator::g::lambda\.0::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:37\)
// ASSERT: regex at creator::g::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:36\)
// (not O2) ASSERT: regex at creator::main::lambda\.0::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:45\)
// ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-031\.cj:44\)

package creator

class R {
    let f: () -> Unit = { =>
        let fut = spawn {
            throw Exception("t11-16m")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

let g: () -> Unit = { =>
    let fut = spawn {
        throw Exception("t11-16t")
    }
    try { fut.get() } catch (e: Exception) {}
}

main(): Int64 {
    let h: () -> Unit = { =>
        let fut = spawn {
            throw Exception("t11-16l")
        }
        try { fut.get() } catch (e: Exception) {}
    }
    let r = R()
    r.f()
    g()
    h()
    return 0
}
