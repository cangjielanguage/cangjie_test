// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Type arguments of inherited types are checked as type arguments of other references.
interface I {
    static func f(): Int64
}

class Impl <: I {
    public static func f(): Int64 {
        7
    }
}

open class C<T> where T <: I {
    public static func callF(): Int64 {
        T.f()
    }
}

class D <: C<I> {}

class E <: C<Impl> {}

type Alias<T> = C<T>

class InvalidAlias <: Alias<I> {}

class ValidAlias <: Alias<Impl> {}

main() {}

// ASSERT: scan-2 can not instantiate 'Generics-T' by interface or abstract class 'Interface-I' for it has unimplemented static member
// ASSERT: scan-1 generic_inherit_unimplemented_static.cj:26:14:
// ASSERT: scan-1 generic_inherit_unimplemented_static.cj:32:29:
// ASSERT: scan 2 errors generated
