// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %diag_json --error-count-limit=all %f -o %output 2>&1 | compare %f

class Box {
    public var n: Int64
    init(n: Int64) { this.n = n }
    exclave init(this @local!, n: Int64) { this.n = n }
}

func plainIntToBox(x: Int64): Box { Box(x) }
exclave func intToLocalBox(x: Int64): Box @local! { Box(x) }
exclave func intToMaybeBox(x: Int64): Box @local? { Box(x) }

func boxToInt(b: Box): Int64 { b.n }
exclave func localBoxToInt(b: Box @local!): Int64 { b.n }

main() {
    // f returns ~local, but g requires @local!: illegal.
    let e1 = plainIntToBox ~> localBoxToInt
    // f returns @local!, but g requires ~local: illegal.
    let e2 = intToLocalBox ~> boxToInt
    // f returns @local?, but g requires @local!: illegal.
    let e3 = intToMaybeBox ~> localBoxToInt
    // f returns @local?, but g requires ~local: illegal.
    let e4 = intToMaybeBox ~> boxToInt
    println("${e1(0)} ${e2(0)} ${e3(0)} ${e4(0)}")
}

// ASSERT: scan-4 "DiagKind": "sema_invalid_binary_expr",
// ASSERT: scan "Errors": 4,
