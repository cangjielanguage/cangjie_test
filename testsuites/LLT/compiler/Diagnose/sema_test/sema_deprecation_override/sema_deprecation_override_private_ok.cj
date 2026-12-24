// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// Private members and constructors are not inherited, so a deprecated private
// function/property or constructor in a grandparent must not be reported as an
// override/redefinition of the same-named member in a derived class.

open class A {
    @Deprecated[strict: true]
    private func f(): Int64 {
        1
    }
}

open class B <: A {}

class C <: B {
    public func f(): Int64 {
        2
    }
}

open class P {
    @Deprecated[strict: true]
    private prop p: Int64 {
        get() {
            1
        }
    }
}

open class Q <: P {}

class R <: Q {
    public prop p: Int64 {
        get() {
            2
        }
    }
}

open class S0 {
    @Deprecated[strict: true]
    private static func g(): Int64 {
        1
    }
}

open class S1 <: S0 {}

class S2 <: S1 {
    public static func g(): Int64 {
        2
    }
}

open class T0 {
    @Deprecated[strict: true]
    public init(i: Int64) {}

    public init() {}
}

open class T1 <: T0 {}

class T2 <: T1 {
    public init(i: Int64) {}
}

main(): Int64 {
    let c = C()
    let r = R()
    let _ = T2(0)
    println(c.f() + r.p + S2.g())
    return 0
}
