// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: verify_coverage.py
// EXEC: %frontendCompiler -O0 --sanitizer-coverage-trace-memcmp %dumpCHIRDebug %f -o %output
// EXEC: %python verify_coverage.py %n\_CHIR

main() {
    let left = [10, 20, 30]
    let right = [10]
    println(left == right)
    println(right == left)
}
