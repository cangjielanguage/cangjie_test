// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Disjoint parent patterns must not make a generic candidate set incomplete.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization --fno-chir-function-inlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default7inspect" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: regex Apply\([^\n]*->@_CN7default8DisjointIG_E5valueH
// ASSERT: regex Apply\([^\n]*->@_CN7default8RepeatedIG_E5valueH
// ASSERT: regex Apply\([^\n]*->@_CN7default6NestedIG_E5valueH
// ASSERT: regex Apply\([^\n]*->@_CN7default6FiniteIG_E5valueH
// ASSERT: regex Apply\([^\n]*->@_CN7default7NominalIG_E5valueH
// ASSERT: scan-not Invoke(

class Box<T> {}
class OtherBox<T> {}

public interface DisjointI<X, Y> { func value(): Int64 }
public interface RepeatedI<X, Y> { func value(): Int64 }
public interface NestedI<X, Y> { func value(): Int64 }
public interface CycleI<X, Y> { func value(): Int64 }
public interface NominalI<X, Y> { func value(): Int64 }

class Disjoint<T> <: DisjointI<T, String> {
    public func value(): Int64 { 1 }
}

class Different <: DisjointI<Int64, Bool> {
    public func value(): Int64 { 10 }
}

class Repeated<T> <: RepeatedI<T, T> {
    public func value(): Int64 { 2 }
}

class Unequal <: RepeatedI<Int64, String> {
    public func value(): Int64 { 20 }
}

class Nested<T> <: NestedI<Box<T>, T> {
    public func value(): Int64 { 3 }
}

class Inconsistent <: NestedI<Box<Int64>, String> {
    public func value(): Int64 { 30 }
}

class Finite<T> <: CycleI<T, Box<T>> {
    public func value(): Int64 { 4 }
}

class Recursive<U> <: CycleI<Box<U>, U> {
    public func value(): Int64 { 40 }
}

class Nominal<T> <: NominalI<T, Box<Int64>> {
    public func value(): Int64 { 5 }
}

class Unrelated<U> <: NominalI<U, OtherBox<Int64>> {
    public func value(): Int64 { 50 }
}

func inspect<T>(a: DisjointI<T, String>, b: RepeatedI<T, T>,
    c: NestedI<Box<T>, T>, d: CycleI<T, Box<T>>, e: NominalI<T, Box<Int64>>): Int64 {
    a.value() + b.value() + c.value() + d.value() + e.value()
}

main(): Int64 {
    if (inspect<Int64>(Disjoint<Int64>(), Repeated<Int64>(), Nested<Int64>(),
        Finite<Int64>(), Nominal<Int64>()) != 15) {
        return 1
    }
    if (inspect<Bool>(Disjoint<Bool>(), Repeated<Bool>(), Nested<Bool>(), Finite<Bool>(), Nominal<Bool>()) != 15) {
        return 2
    }
    if (Different().value() + Unequal().value() + Inconsistent().value() +
        Recursive<Int64>().value() + Unrelated<Int64>().value() != 150) {
        return 3
    }
    return 0
}
