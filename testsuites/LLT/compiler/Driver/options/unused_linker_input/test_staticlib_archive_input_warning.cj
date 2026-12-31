// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// An '.a' input is a linker input as well, so '--output-type=staticlib' does
// not consume it and the driver warns about it.

// DEPENDENCE: helper.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC: %compiler %cmp_opt %experimental_opt --output-type=staticlib helper.o -o libhelper.a
// EXEC-PIPE: %compiler %cmp_opt --output-type=staticlib %f libhelper.a -o libtest.a 2>&1 | compare %f
// ASSERT: regex warning.*: '.*libhelper\.a': linker input file unused because linking not done
// ASSERT: regex note: this warning can be suppressed by setting the compiler option .-Woff driver-arg

public func addOne(a: Int64): Int64 {
    return a + 1
}
