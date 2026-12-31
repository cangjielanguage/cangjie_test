// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Partial overlap can require substitutions on both sides of the parent types.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization --fno-chir-function-inlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default7inspect" > candidates.txt
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default7GeneralIG_E5scope" >> candidates.txt
// EXEC: %cat candidates.txt | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: regex Invoke\(Class-[^\n]*MixedI[^\n]*->@[^\n]*5valueH
// ASSERT: regex Invoke\(Class-[^\n]*EqualI[^\n]*->@[^\n]*5valueH
// ASSERT: scan-not Apply(

public interface MixedI<X, Y> { func value(): Int64 }
public interface EqualI<X, Y> { func value(): Int64 }

class General<T> <: MixedI<T, String> {
    public func value(): Int64 { 1 }
    public func scope(i: MixedI<Bool, T>): Int64 { i.value() }
}

class Special<U> <: MixedI<Int64, U> {
    public func value(): Int64 { 2 }
}

class Fixed<U> <: MixedI<Bool, U> {
    public func value(): Int64 { 3 }
}

class Equal<T> <: EqualI<T, T> {
    public func value(): Int64 { 10 }
}

class Partial<U> <: EqualI<Int64, U> {
    public func value(): Int64 { 20 }
}

func inspect<T>(a: MixedI<T, String>, b: EqualI<T, T>): Int64 {
    a.value() + b.value()
}

main(): Int64 {
    if (inspect<Int64>(General<Int64>(), Equal<Int64>()) != 11) {
        return 1
    }
    if (inspect<Int64>(Special<String>(), Partial<Int64>()) != 22) {
        return 2
    }
    if (inspect<Int64>(General<Int64>(), Partial<Int64>()) != 21) {
        return 3
    }
    if (inspect<Bool>(General<Bool>(), Equal<Bool>()) != 11) {
        return 4
    }
    // General's type parameter denotes different instantiations in the parent
    // pattern and in scope's parameter: do not capture one with the other.
    let holder = General<String>()
    if (holder.scope(General<Bool>()) != 1 || holder.scope(Fixed<String>()) != 3) {
        return 5
    }
    return 0
}
