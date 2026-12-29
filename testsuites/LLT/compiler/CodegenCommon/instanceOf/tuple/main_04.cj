// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

open class Base {}

class Sub <: Base {}

interface Checker {
    func run<T>(x: T): Bool
}

class Impl1 <: Checker {
    public func run<T>(x: T): Bool {
        let t = (0x41414141, x)
        return t is (Int64, Sub)
    }
}

class Impl2 <: Checker {
    public func run<T>(x: T): Bool {
        return x is Base && false
    }
}

func checkGeneric<T>(x: T): Bool {
    let t = (x, 1)
    return t is (Sub, Int64)
}

func checkGenericParam<T>(t: (T, Int64)): Bool {
    return t is (Sub, Int64)
}

func checkNestedGeneric<T>(x: T): Bool {
    let t = ((x, 1), 2)
    return t is ((Sub, Int64), Int64)
}

var pick: Int64 = 0

main() {
    let b: Base = Sub()
    let concrete: (Base, Int64) = (b, 1)
    if (!(concrete is (Sub, Int64))) {
        return 1
    }
    if (!checkGeneric<Base>(b)) {
        return 2
    }
    if (!checkGenericParam<Base>(concrete)) {
        return 3
    }
    if (!checkNestedGeneric<Base>(b)) {
        return 4
    }
    let checkers: Array<Checker> = [Impl1(), Impl2()]
    if (!checkers[pick].run<Base>(b)) {
        return 5
    }
    if (checkGeneric<Base>(Base())) {
        return 6
    }
    if (checkGenericParam<Base>((Base(), 1))) {
        return 7
    }
    if (checkers[pick].run<Base>(Base())) {
        return 8
    }
    return 0
}
