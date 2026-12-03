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
// TC-CREATOR-030 spawn host = interface default method and extend method
// with optimization off: creator frames = creator::I::launch() (attributed to the interface) and creator::Int64::launchX()
// with O2 optimization on: the interface default method survives via virtual dispatch (creator frame alive); extend inlines into main, collapsed frame = main@call line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::I::launch::lambda\.0\(\)\(.*TC-CREATOR-030\.cj:28\)
// ASSERT: regex at creator::I::launch\(\)\(.*TC-CREATOR-030\.cj:27\)
// (not O2) ASSERT: regex at creator::Int64::launchX::lambda\.0\(\)\(.*TC-CREATOR-030\.cj:39\)
// (not O2) ASSERT: regex at creator::Int64::launchX\(\)\(.*TC-CREATOR-030\.cj:38\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-030\.cj:48\)

package creator

interface I {
    func launch(): Unit {
        let fut = spawn {
            throw Exception("t11-15i")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

class Impl <: I {}

extend Int64 {
    func launchX(): Unit {
        let fut = spawn {
            throw Exception("t11-15x")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

main(): Int64 {
    let i: I = Impl()
    i.launch()
    7.launchX()
    return 0
}
