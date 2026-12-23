// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o %output

package probe

public interface I {
    static func f(): Int64
}

public interface Runner {
    static func run(): Int64
}

public class C<T> <: Runner where T <: I {
    public static func run(): Int64 {
        T.f()
    }
}

public open class Wrap<U> where U <: Runner {
    public static func go(): Int64 {
        U.run()
    }
    public static func constant(): Int64 {
        1
    }
}

public class Impl <: I {
    public static func f(): Int64 {
        42
    }
}

public class D <: Wrap<C<Impl>> {}
