// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// '--output-type=staticlib' archives only the objects it compiles, so an '.o'
// input on the command line is a linker input that is never consumed. The
// driver warns about it instead of dropping it silently.

// DEPENDENCE: helper.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC-PIPE: %compiler %cmp_opt --output-type=staticlib %f helper.o -o libtest.a 2>&1 | compare %f
// ASSERT: regex warning.*: '.*helper\.o': linker input file unused because linking not done
// ASSERT: regex note: this warning can be suppressed by setting the compiler option .-Woff driver-arg

public func addOne(a: Int64): Int64 {
    return a + 1
}
