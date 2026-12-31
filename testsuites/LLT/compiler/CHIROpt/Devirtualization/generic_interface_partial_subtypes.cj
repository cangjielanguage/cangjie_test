// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization --fno-chir-function-inlining %dumpCHIRDebug -Woff unused %n.cj
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default2CAIG_E1G" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 -g %n.cj -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: regex Invoke\(Class-[^\n]*->@_CN7default1IIG_E1fH
// ASSERT: scan-not ->@_CN7default2CAIG_E1fH

func driver(j: J<Int64>, i: I<Int64>): Int64 {
    var t: Int64 = 0
    for (x in 0..25) { t = t + x }
    return j.G(i) + t
}

public interface I<X> {
    func f(): Int64
}

public interface J<X> {
    func G(i: I<X>): Int64
}

public open class CA<T> <: I<T> & J<T> {
    public func f(): Int64 { 1 }
    public func G(i: I<T>): Int64 {
        var t: Int64 = 0
        for (x in 0..25) { t = t + x }
        return i.f() + t
    }
}

public class CB <: I<Int64> {
    public override func f(): Int64 { 2 }
}

main(): Int64 {
    let c: CA<Int64> = CA<Int64>()
    let j: J<Int64> = c
    if (driver(j, CB()) != 602 || driver(j, c) != 601) { return 1 }
    return 0
}
