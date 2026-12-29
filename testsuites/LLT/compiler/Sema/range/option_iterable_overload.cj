// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %typecheck %noColor %f 2>&1 | compare %f
// ASSERT: scan ambiguous match for function call 'pick'

func pick(_: Option<Iterable<Int8>>): Int64 { 8 }
func pick(_: Option<Iterable<Int64>>): Int64 { 64 }

main() {
    let result = pick(1..10)
    println(result)
}
