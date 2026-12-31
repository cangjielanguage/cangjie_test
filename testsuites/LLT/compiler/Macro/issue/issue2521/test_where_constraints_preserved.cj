// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: define.cj
// EXEC: %compiler %cmp_macro define.cj
// EXEC: %run_macro %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args
// ASSERT: scan impl: 42
// ASSERT: scan base: 1

import define.CheckTwoConstraints

public interface Service {
    @CheckTwoConstraints
    func handle<T, U>(a: T, _: U): Unit where T <: ToString, U <: Hashable
}

public class Impl <: Service {
    public func handle<T, U>(a: T, _: U): Unit where T <: ToString, U <: Hashable {
        println("impl: ${a}")
    }
}

public abstract class Base {
    @CheckTwoConstraints
    public open func handle<T, U>(a: T, _: U): Unit where T <: ToString, U <: Hashable
}

public class Sub <: Base {
    public override func handle<T, U>(a: T, _: U): Unit where T <: ToString, U <: Hashable {
        println("base: ${a}")
    }
}

main() {
    let s: Service = Impl()
    s.handle<Int64, Int64>(42, 7)
    let base: Base = Sub()
    base.handle<Int64, Int64>(1, 2)
}
