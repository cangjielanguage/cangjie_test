// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %diag_json %f -o %output

class Box {
    public var v: Int64 = 42
}

sealed abstract class Base {}

type BaseAlias = Base

class A <: BaseAlias {
    public let box: Box = Box()
    public init() {}
}

class B <: BaseAlias {
    public let raw: Int64 = 0xdeadbeef
    public init() {}
}

func confuse(x: Base): Int64 {
    match (x) {
        case a: A => a.box.v
    }
}

main() {
    println(confuse(A()))
}

// ASSERT: scan-1 sema_nonexhuastive_patterns
// ASSERT: scan "Errors": 1
