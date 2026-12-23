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

public interface I<T> {
    func foo(): Int64 {
        2
    }
}

public interface K {
    func bar(): Int64 {
        4
    }
}

public class Marker {}

public class Box<T> {}

public open class A<T> {
    public open func foo(): Int64 {
        1
    }
}

extend<T> A<T> <: I<T> {}

public open class B <: A<Int64> {
    public open override func foo(): Int64 {
        return super.foo() + 1
    }
}

public class C <: B {
    public override func foo(): Int64 {
        return super.foo() + 1
    }
}

public class G<U> <: A<U> {
    public override func foo(): Int64 {
        return super.foo() + 2
    }
}

public open class P<T> {
    public open func foo(): Int64 {
        1
    }
}

extend<T> P<Box<T>> <: I<T> {}

public class PB <: P<Box<Int64>> {
    public override func foo(): Int64 {
        5
    }
}

public class PG<U> <: P<Box<U>> {
    public override func foo(): Int64 {
        6
    }
}

public open class D<T> {
    public open func bar(): Int64 {
        1
    }
}

extend<T> D<T> <: K where T <: Marker {}

public class E <: D<Int64> {}

main(): Int64 {
    let b: I<Int64> = B()
    if (b.foo() != 2) {
        return 1
    }
    let c: I<Int64> = C()
    if (c.foo() != 3) {
        return 2
    }
    let g: I<Int64> = G<Int64>()
    if (g.foo() != 3) {
        return 3
    }
    let pb: I<Int64> = PB()
    if (pb.foo() != 5) {
        return 4
    }
    let pg: I<Int64> = PG<Int64>()
    if (pg.foo() != 6) {
        return 5
    }
    let x: Any = B()
    if (!(x is I<Int64>)) {
        return 6
    }
    let y: Any = E()
    if (y is K) {
        return 7
    }
    return 0
}
