// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

func save(f: () -> C): () -> C { f }
func conditional(f: () -> C, call: Bool): Int64 {
    if (call) { let _ = f() }
    42
}
class C {
    let factory = save({ => C() })
    let value = conditional({ => C() }, false)
    init() {}
}
main(): Int64 {
    if (C().factory().value == 42) { return 0 }
    1
}
