// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// When '.o' files are the only input, '--output-type=staticlib' archives them,
// so the inputs are consumed and no warning is emitted.

// DEPENDENCE: helper.c
// EXEC: %clang %clang_opt helper.c -o helper.o
// EXEC-PIPE: %compiler %cmp_opt %experimental_opt --output-type=staticlib helper.o -o libonly.a 2>&1 | compare %f
// ASSERT: scan-not linker input file unused

public func addOne(a: Int64): Int64 {
    return a + 1
}
