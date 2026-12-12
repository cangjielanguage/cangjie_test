// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: verify_switch_release.py
// EXEC: %frontendCompiler -O2 -g --sanitizer-coverage-trace-compares %dumpCHIRDebug %f -o %output
// EXEC: %python verify_switch_release.py %n\_CHIR
// EXEC: %frontendCompiler -O2 --sanitizer-coverage-trace-compares %dumpCHIRDebug %f -o %output
// EXEC: %python verify_switch_release.py %n\_CHIR

main(args: Array<String>) {
    let value = match (args.size) {
        case 1 => 10
        case 7 => 70
        case 23 => 230
        case _ => 0
    }
    println(value)
}
