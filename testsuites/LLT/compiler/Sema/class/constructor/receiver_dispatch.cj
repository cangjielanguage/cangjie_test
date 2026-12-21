// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

open class Base {
    public open func value(): Int64 { 7 }
}

class Derived <: Base {
    public override func value(): Int64 { 9 }
    public func fromBase(): Int64 { ((super)).value() }
    public func fromRef(): Int64 {
        let read = (super).value
        read()
    }
    public func fromLambda(): Int64 {
        let read = { => ((this)).value() }
        read()
    }
}

main(): Int64 {
    let d = Derived()
    if (d.fromBase() != 7 || d.fromRef() != 7 || d.fromLambda() != 9) {
        return 1
    }
    0
}
