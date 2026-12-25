// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: helper.c helper2.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC: %clang %clang_opt helper2.c -o helper2.o
// EXEC-PIPE: %compiler %cmp_opt %diag_json --output-type=staticlib %f helper.o helper2.o -o libtest.a 2>&1 | compare %f
// ASSERT: scan-1 "Diags"
// ASSERT: scan-1 "Num"
// ASSERT: scan-2 linker input file unused because linking not done
// ASSERT: scan "Warnings": 2,
// ASSERT: scan "PrintedWarnings": 2

public func addOne(a: Int64): Int64 {
    return a + 1
}
