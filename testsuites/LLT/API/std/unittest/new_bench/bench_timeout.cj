/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f
// EXEC-PIPE-0: %run %run_opt %output --no-color 2>&1 | compare %f
// ASSERT: scan [ FAILED ] CASE: slowBench
// ASSERT: scan Execution time exceeded specified timeout.
// ASSERT: scan Summary: TOTAL: 2
// ASSERT: scan PASSED: 1
// ASSERT: scan FAILED: 1
// ASSERT: scan-not Any failure in benchmark stops it.
// ASSERT: scan-not An exception has occurred

import std.unittest.*
import std.unittest.testmacro.*

@Test
@Configure[minDuration: Duration.nanosecond, warmup: Duration.nanosecond, minBatches: 1, batchSize: 1]
class FooTest {
    // The timeout fires while this benchmark is still warming up. runBenchmarks() has to
    // return and report the benchmark as failed; the timeout result must not be delivered
    // as a BenchmarkStoppedError thrown on the killer thread (printed as
    // "Exception: Any failure in benchmark stops it.").
    @Bench
    @Timeout[Duration.millisecond * 500]
    func slowBench(): Unit {
        sleep(Duration.second)
    }

    @Bench
    func fastBench(): Unit {}
}

main(): Int64 {
    let report = FooTest().asTestSuite().runBenchmarks()
    report.reportTo(ConsoleReporter(colored: false))
    return 0
}
