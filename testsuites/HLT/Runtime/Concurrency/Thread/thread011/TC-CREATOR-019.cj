/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-019 no residue across thread object reuse (indirect): 2000 short-lived tasks first, then one crashing thread each
// with optimization off: each creator frame exactly once; with O2 optimization on: launchA/B inline into main, collapsed frames = main@call lines
// reuse is decided by the runtime scheduler and cannot be forced from outside
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: scan-1 at creator::launchA()
// (not O2) ASSERT: scan-1 at creator::launchB()
// (not O2) ASSERT: regex at creator::launchA\(\)\(.*TC-CREATOR-019\.cj:29\)
// (not O2) ASSERT: regex at creator::launchB\(\)\(.*TC-CREATOR-019\.cj:35\)
// (not O2) ASSERT: regex at creator::launchA::lambda\.0\(\)\(.*TC-CREATOR-019\.cj:30\)
// (not O2) ASSERT: regex at creator::launchB::lambda\.0\(\)\(.*TC-CREATOR-019\.cj:36\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-019\.cj:47\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-019\.cj:48\)

package creator

func launchA(): Unit {
    let fut = spawn {
        throw Exception("t11-21a")
    }
    try { fut.get() } catch (e: Exception) {}
}
func launchB(): Unit {
    let fut = spawn {
        throw Exception("t11-21b")
    }
    try { fut.get() } catch (e: Exception) {}
}

main(): Int64 {
    for (i in 0..1000) {
        spawn { let _ = i * 2 }
        spawn { let _ = i + 1 }
    }
    sleep(Duration.second)
    launchA()
    launchB()
    return 0
}
