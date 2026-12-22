// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

open class Base {
    public let value: Int64
    private init() { value = 0 }
    public init(x!: Int64 = 7) { value = x }
}

class Derived <: Base {
    public init() {}
}

class Generated <: Base {}

open class Reversed {
    public let value: Int64
    public init(x!: Int64 = 9) { value = x }
    private init() { value = 0 }
}

class Child <: Reversed {}

main(): Int64 {
    if (Derived().value != 7 || Generated().value != 7 || Child().value != 9) {
        return 1
    }
    0
}
