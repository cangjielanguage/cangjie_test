// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux) EXEC: %compiler %cmp_opt %f -o %output
// (Linux) RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 && %cat cj-runtime-cpu-profile.json | compare %f
// ASSERT: scan duplicate start: Failed to start cpu profiling.
// ASSERT: scan stop on /dev/null: Failed to stop cpu profiling.
// ASSERT: scan duplicate stop: Failed to stop cpu profiling.
// ASSERT: scan "nodes"
// ASSERT: scan "samples"
// ASSERT: scan-not An exception has occurred

import std.fs.*
import std.runtime.*

func printProfilingFailure(label: String, operation: () -> Unit): Unit {
    try {
        operation()
    } catch (e: Exception) {
        println("${label}: ${e.message}")
    }
}

main(): Unit {
    let profilePath = Path("cj-runtime-cpu-profile.json")
    startCPUProfiling()
    printProfilingFailure("duplicate start", { => startCPUProfiling() })
    // /dev/null opens successfully but does not support truncation.
    printProfilingFailure("stop on /dev/null", { => stopCPUProfiling(Path("/dev/null")) })

    startCPUProfiling()
    sleep(50 * Duration.millisecond)
    stopCPUProfiling(profilePath)
    printProfilingFailure("duplicate stop", { => stopCPUProfiling(profilePath) })
}
