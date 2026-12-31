// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// '--warn-off deprecated' suppresses another warning group, so the driver
// warning about a linker input that is never consumed must still be printed.

// DEPENDENCE: helper.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC-PIPE: %compiler %cmp_opt --warn-off deprecated --output-type=staticlib %f helper.o -o libtest.a 2>&1 | compare %f
// ASSERT: regex warning.*: '.*helper\.o': linker input file unused because linking not done

public func addOne(a: Int64): Int64 {
    return a + 1
}
