// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

open class Box {
    public var n: Int64
    init(n: Int64) { this.n = n }
}

class DerivedBox <: Box {
    init(n: Int64) { super(n) }
}

func makeNamed(x!: Int64): Box { Box(x) }
func make(x: Int64): Box { Box(x) }
func makeDerivedNamed(x!: Int64): DerivedBox { DerivedBox(x) }
func take(b: Box): Int64 { b.n }
func takeMaybe(b: Box @local?): Int64 { b.n }
func takeMaybeNamed(b!: Box @local?): Int64 { b.n }
func takeOption(b: Option<Box>): Int64 { b.getOrThrow().n }

main() {
    let a = makeNamed ~> takeMaybe
    let b = make ~> takeMaybeNamed
    let c = makeDerivedNamed ~> take
    let d = makeNamed ~> takeOption
}

// ASSERT: scan-4 "DiagKind": "sema_fail_flow_expr_operand_has_named_param",
// ASSERT: scan "Errors": 4,
