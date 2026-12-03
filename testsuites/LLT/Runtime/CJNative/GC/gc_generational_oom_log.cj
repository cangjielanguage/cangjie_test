// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux or Darwin or Windows) EXEC: %compiler %cmp_opt -O0 %f -o %output
// (Linux or Darwin) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=32MB MRT_LOG_PATH=./full.log MRT_LOG_FILE_SIZE=1MB %run_opt %output full.log
// (Linux or Darwin) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=32MB MRT_LOG_PATH=./rotated.log MRT_LOG_FILE_SIZE=1KB %run_opt %output rotated.log
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=32MB" && set "MRT_LOG_PATH=.\full.log" && set "MRT_LOG_FILE_SIZE=1MB" && %run %run_opt %output full.log
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=32MB" && set "MRT_LOG_PATH=.\rotated.log" && set "MRT_LOG_FILE_SIZE=1KB" && %run %run_opt %output rotated.log

import std.fs.*
import std.runtime.*

main(args: Array<String>): Unit {
    let live = Array<UInt8>(18 * 1024 * 1024, repeat: 7)
    try {
        blackBox(Array<UInt8>(18 * 1024 * 1024, repeat: 1))
        throw Exception("allocation exceeded the configured heap")
    } catch (_: OutOfMemoryError) {
        let log = String.fromUtf8(File.readFrom(args[0]))
        if (!log.contains("throw an OutOfMemory exception")) {
            throw Exception("missing allocation failure in the runtime log")
        }
        if (args[0] == "full.log") {
            if (!log.contains("region statistics when gc ends") ||
                !log.contains("sweepable young regions") || !log.contains("sweepable old regions")) {
                throw Exception("missing generational region statistics")
            }
        } else if (log.contains("region statistics when gc ends")) {
            // Rotation rewinds the file, replacing the start of the region report.
            throw Exception("the runtime did not rotate the allocation failure log")
        }
    }
    blackBox(live)
}
