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
// TC-CREATOR-018 concurrent spawn stress without cross-talk: 4 spawn sites x 25 threads, all crash
// with optimization off: 100 reports, each site's creator frame text appears exactly 25 times (cross-talk/loss shifts counts)
// with O2 optimization on: concurrent reports interleave or lose frames; only the total report count is asserted
// ASSERT: scan-100 An exception has occurred
// (not O2) ASSERT: scan-25 at creator::launch0()
// (not O2) ASSERT: scan-25 at creator::launch1()
// (not O2) ASSERT: scan-25 at creator::launch2()
// (not O2) ASSERT: scan-25 at creator::launch3()
// (not O2) ASSERT: regex at creator::launch0\(\)\(.*TC-CREATOR-018\.cj:31\)
// (not O2) ASSERT: regex at creator::launch1\(\)\(.*TC-CREATOR-018\.cj:37\)
// (not O2) ASSERT: regex at creator::launch2\(\)\(.*TC-CREATOR-018\.cj:43\)
// (not O2) ASSERT: regex at creator::launch3\(\)\(.*TC-CREATOR-018\.cj:49\)

package creator

import std.collection.ArrayList

func launch0(): Unit {
    let fut = spawn {
        throw Exception("t11-20a")
    }
    try { fut.get() } catch (e: Exception) {}
}
func launch1(): Unit {
    let fut = spawn {
        throw Exception("t11-20b")
    }
    try { fut.get() } catch (e: Exception) {}
}
func launch2(): Unit {
    let fut = spawn {
        throw Exception("t11-20c")
    }
    try { fut.get() } catch (e: Exception) {}
}
func launch3(): Unit {
    let fut = spawn {
        throw Exception("t11-20d")
    }
    try { fut.get() } catch (e: Exception) {}
}

main(): Int64 {
    let fs = ArrayList<Future<Unit>>()
    for (i in 0..25) { fs.add(spawn { launch0() }) }
    for (i in 0..25) { fs.add(spawn { launch1() }) }
    for (i in 0..25) { fs.add(spawn { launch2() }) }
    for (i in 0..25) { fs.add(spawn { launch3() }) }
    for (f in fs) {
        try { f.get() } catch (e: Exception) {}
    }
    return 0
}
