// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface IA {
    func f(): Int64
}

abstract class AbstractBase<T> {
    public func f(): Int64
}

extend AbstractBase<Int64> <: IA {}

class SubA1 <: AbstractBase<Int64> {
    public override func f(): Int64 {
        200
    }
}

class SubA2 <: AbstractBase<Int64> {
    public override func f(): Int64 {
        300
    }
}

func makeIA(flag: Bool): IA {
    if (flag) {
        SubA1()
    } else {
        SubA2()
    }
}

func callIA(x: IA): Int64 {
    return x.f()
}

interface IB {
    func foo(): Int64
}

open class Box {
    public open func foo(): Int64 {
        111
    }
}

extend Box <: IB {}

class SubB <: Box {
    public override func foo(): Int64 {
        222
    }
}

var dynFlag: Bool = true

func makeBox(flag: Bool): Box {
    if (flag) {
        SubB()
    } else {
        Box()
    }
}

func callIB(x: IB): Int64 {
    return x.foo()
}

main(): Int64 {
    if (callIA(makeIA(true)) != 200) {
        return 1
    }
    if (callIA(makeIA(false)) != 300) {
        return 2
    }
    let s = SubB()
    let b: Box = SubB()
    let i: IB = SubB()
    let dynB: Box = makeBox(dynFlag)
    let dynI: IB = makeBox(dynFlag)
    if (s.foo() != 222 || b.foo() != 222 || i.foo() != 222 || dynB.foo() != 222 || callIB(dynI) != 222) {
        return 3
    }
    return 0
}
