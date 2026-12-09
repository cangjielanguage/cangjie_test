// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux) EXEC: %compiler %cmp_opt %f -o %output
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=v MRT_REPORT=./ MRT_STACK_CHECK=true cjStackGrow=1 %run_opt %output %run_args
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=d cjEnableHeapVerify=1x MRT_STACK_CHECK=1 %run_opt %output %run_args
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=i MRT_STACK_CHECK=TRUE MRT_LOG_PATH=./ %run_opt %output %run_args
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=w cjEnableHeapVerify=2x cjEnableGC= cjHeapSize=4MB cjRegionSize=4KB cjExemptionThreshold=1 cjHeapUtilization=1 cjHeapGrowth=0.1 cjAllocationRate=0.1 cjAllocationWaitTime=1ns cjGCThreshold=1KB cjGarbageThreshold=1 cjGCInterval=1ns cjBackupGCInterval=1ns cjStackSize=64KB cjProcessorNum=1 %run_opt %output
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=f cjEnableHeapVerify=3x cjEnableGC=01 cjHeapSize=32MB cjRegionSize=2048KB cjExemptionThreshold=0.000001 cjHeapUtilization=0.000001 cjHeapGrowth=0.000001 cjAllocationRate=0.000001 cjAllocationWaitTime=1us cjGCThreshold=1KB cjGarbageThreshold=0 cjGCInterval=1ms cjBackupGCInterval=1s cjStackSize=1MB cjProcessorNum=2 %run_opt %output
// (Linux) RUN-EXEC: %run env MRT_LOG_LEVEL=s %run_opt %output %run_args
// (Linux) RUN-EXEC-PIPE: %run env MRT_LOG_LEVEL=x MRT_REPORT=x cjStackGrow=2 cjEnableGC=9 MRT_STACK_CHECK=invalid %run_opt %output %run_args 2>&1 | compare invalid-options.txt
// (Linux) RUN-EXEC-PIPE: %run env MRT_LOG_LEVEL=verbose MRT_LOG_FILE_SIZE=invalid MRT_LOG_PATH=invalid cjStackSize=64TB MRT_REPORT=./missing-log-directory/report.log cjStackGrow=invalid %run_opt %output %run_args 2>&1 | compare invalid-log-destination.txt
// (Linux) RUN-EXEC: %run env 'MRT_LOG_LEVEL= i ' 'MRT_REPORT=./runtime report.log' MRT_LOG_FILE_SIZE=1GB cjProcessorNum=+1 cjAllocationWaitTime=2us %run_opt %output && test -f runtimereport.log
// (Linux) RUN-EXEC-PIPE: %run env MRT_LOG_LEVEL=e cjProcessorNum=08 cjStackSize=2GB cjRegionSize=4MB cjGCInterval=s cjBackupGCInterval=2xs %run_opt %output 2>&1 | compare invalid-limits-and-intervals.txt
// (Linux) RUN-EXEC-PIPE: %run env cjRegionSize=64KB cjPinnedRegionSize=128KB cjLargeThresholdSize=16MB cjLocalRegionMaxSize=invalid %run_opt %output 2>&1 | compare invalid-region-sizes.txt

// (Linux) RUN-EXEC-PIPE: %run env MRT_REPORT=/dev/null cjEnableGC=0 cjLargeThresholdSize=1KB cjProcessorNum=1000000 %run_opt %output disabled 2>&1 | compare gc-disabled.txt
// (Linux) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjHeapSize=1KB cjRegionSize=1KB cjHeapGrowth=+ cjHeapUtilization=1.1 cjExemptionThreshold=1.1 cjGarbageThreshold=1.1 cjProcessorNum=+ cjGCInterval='1 MS' cjBackupGCInterval=2s MRT_LOG_HEAP_VERIFY=./ %run_opt %output 2>&1 | compare invalid-heap-settings.txt
// (Linux and x86) RUN-EXEC-PIPE: %run env cjLocalRegionMaxSize=18446744073709551615KB %run_opt %output 2>&1 | compare local-region-overflow.txt

import std.runtime.*

main(args: Array<String>): Unit {
    if (args.contains("disabled")) {
        let before = getGCCount()
        gc(heavy: true)
        println("collection count changed: ${getGCCount() != before}")
    }
    println("runtime started")
}

// SEPARATE-FILE: invalid-options.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported in MRT_LOG_LEVEL.
// ASSERT: scan Unsupported MRT_REPORT parameter.
// ASSERT: scan unsupported cjStackGrow
// ASSERT: scan Unsupported cjEnableGC
// ASSERT: scan unsupported MRT_STACK_CHECK

// SEPARATE-FILE: invalid-log-destination.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjStackSize parameter.
// ASSERT: scan Unsupported in MRT_LOG_LEVEL length.
// ASSERT: scan Unsupported MRT_LOG_FILE_SIZE parameter.
// ASSERT: scan MRT_LOG_PATH is not a valid path

// SEPARATE-FILE: invalid-limits-and-intervals.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjStackSize parameter.
// ASSERT: scan Unsupported cjProcessorNum parameter.
// ASSERT: scan Unsupported cjRegionSize parameter.
// ASSERT: scan Unsupported cjGCInterval parameter.
// ASSERT: scan Unsupported cjBackupGCInterval parameter.

// SEPARATE-FILE: invalid-region-sizes.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjLargeThresholdSize parameter.
// ASSERT: scan Unsupported cjLocalRegionMaxSize parameter:
// ASSERT: scan Unsupported cjPinnedRegionSize parameter.

// SEPARATE-FILE: gc-disabled.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjLargeThresholdSize parameter.
// ASSERT: scan Unsupported cjProcessorNum parameter.
// ASSERT: scan collection count changed: false

// SEPARATE-FILE: invalid-heap-settings.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjExemptionThreshold parameter.
// ASSERT: scan Unsupported cjHeapUtilization parameter.
// ASSERT: scan Unsupported cjGarbageThreshold parameter.

// SEPARATE-FILE: local-region-overflow.txt
// ASSERT: scan runtime started
// ASSERT: scan-not An exception has occurred
// ASSERT: scan Unsupported cjLocalRegionMaxSize parameter:
