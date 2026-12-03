// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %f -Woff all %diag_json --error-count-limit=all 2>&1 | compare %f

class Value {
    init() {}
    exclave init(this @local!) {}
}

struct Operand {
    public operator func -(): Value @local! { exclave { Value() @local! } }
    public operator func +(other: Operand): Value @local! { exclave { Value() @local! } }
    public operator func [](index: Int64): Value @local! { exclave { Value() @local! } }
    public operator func ()(): Value @local! { exclave { Value() @local! } }
}

func consume(value: Value) {}

main() {
    let operand = Operand()
    consume(-operand)
    consume(operand + operand)
    consume(operand[0])
    consume(operand())
}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "DiagKind": "sema_no_match_operator_function_call",
// ASSERT: scan "Errors": 4,
