/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DESC: Windows 常规短命令行不触发 rsp；含空格输出目录参数语义与改动前一致
// (host_win & target_win) EXEC-PIPE: %compiler %cmp_opt %f -o %output --verbose 2>&1 | compare %f
// (host_win & target_win) ASSERT: scan-not cjc-rsp-
// (host_win & target_win) RUN-EXEC: %run %run_opt %output %run_args
// (host_win & target_win) EXEC: if not exist "out with space" md "out with space"
// (host_win & target_win) EXEC: %compiler %cmp_opt %f -o "out with space\out.exe"
// (host_win & target_win) RUN-EXEC: %run %run_opt "out with space\out.exe" %run_args

main(): Int64 {
    println("Hello regression")
    return 0
}
