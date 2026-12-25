// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A '.bc' input is compiled and archived by '--output-type=staticlib', so it is
// consumed and no warning is emitted.

// EXEC: %frontendCompiler %f -o lib.bc
// EXEC-PIPE: %compiler %cmp_opt --output-type=staticlib %f lib.bc -o libtest.a 2>&1 | compare %f
// ASSERT: scan-not linker input file unused

main() {
    return 0
}
