// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %compile_lib_opt %f -o %output

interface I {
    static func f(): Int64
}

interface Runner {
    static func run(): Int64
}

class C<T> <: Runner where T <: I {
    public static func run(): Int64 {
        T.f()
    }
}

class Wrap<U> where U <: Runner {
    public static func go(): Int64 {
        U.run()
    }
}

func go<U>(): Int64 where U <: Runner {
    U.run()
}

main() {
    println(Wrap<C<I>>.go())
}

// ASSERT: scan-1 error: can not instantiate 'Generics-T' by interface or abstract class 'Interface-I' for it has unimplemented static member
// ASSERT: scan-1 nested_reference_static_member_class.cj:34:20:
// ASSERT: scan-1 1 error generated
