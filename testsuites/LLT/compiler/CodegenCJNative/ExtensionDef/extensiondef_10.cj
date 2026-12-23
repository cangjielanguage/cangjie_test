// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

package inc

public interface I1 {
    func foo(): Int64 {
        2
    }
}

public interface I2 {
    static func bar(): Int64 {
        -1
    }
}

public interface I3 {
    func baz(): Int64 {
        4
    }
}

public open class Root {}

extend Root <: I3 {}

public open class A <: Root {
    public open func foo(): Int64 {
        1
    }
}

extend A {}

extend A <: I1 & I2 {}

public open class B <: A {
    public open override func foo(): Int64 {
        return super.foo() + 1
    }
}

public class C <: B {
    public override func foo(): Int64 {
        return super.foo() + 1
    }
}

main(): Int64 {
    let b: I1 = B()
    if (b.foo() != 2) {
        return 1
    }
    let c: I1 = C()
    if (c.foo() != 3) {
        return 2
    }
    if (!(B() is I2) || !(C() is I2)) {
        return 3
    }
    if (!(B() is I3) || !(C() is I3)) {
        return 4
    }
    let i3: I3 = B()
    if (i3.baz() != 4) {
        return 5
    }
    return 0
}
