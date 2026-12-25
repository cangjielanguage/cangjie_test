// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// '--output-type=obj' also stops before linking, so an '.o' input on the
// command line is a linker input that is never consumed and the driver warns
// about it.

// DEPENDENCE: helper.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC-PIPE: %compiler %cmp_opt %experimental_opt --output-type=obj %f helper.o -o objtest.o 2>&1 | compare %f
// ASSERT: regex warning.*: '.*helper\.o': linker input file unused because linking not done
// ASSERT: regex note: this warning can be suppressed by setting the compiler option .-Woff driver-arg

main() {
    return 0
}
