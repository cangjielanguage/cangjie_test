/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DESC: Linux/macOS 宿主常规编译不生成 rsp，行为与改动前一致
// (host_linux & target_linux) EXEC: %compiler %cmp_opt %f -o %output --verbose 2>&1
// (host_linux & target_linux) ASSERT: scan-not cjc-rsp-
// (host_linux & target_linux) RUN-EXEC: %run %run_opt %output %run_args
// (host_linux & target_linux) ASSERT: scan Hello posix
// (host_mac & target_mac) EXEC: %compiler %cmp_opt %f -o %output --verbose 2>&1
// (host_mac & target_mac) ASSERT: scan-not cjc-rsp-
// (host_mac & target_mac) RUN-EXEC: %run %run_opt %output %run_args
// (host_mac & target_mac) ASSERT: scan Hello posix

main(): Int64 {
    println("Hello posix")
    return 0
}
