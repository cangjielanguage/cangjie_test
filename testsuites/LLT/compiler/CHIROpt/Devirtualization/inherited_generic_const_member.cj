// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization %disableFuncInlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default3Sub12implicitThisHv" | compare %f
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -Os %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -Oz %f -o %output
// EXEC: %run %output
// ASSERT: scan Class-_CN7default4ImplIG_E<Int64>& = ClassStaticCast(
// ASSERT: regex Apply\([^\n]*->@_CIN7default4ImplIG_E5valueHv\$lCN7default4ImplIG_El
// ASSERT: scan-not Invoke(
// ASSERT: scan-not Generic-

interface I {
    func value(): Int64
}

class Impl<T> <: I {
    let result: Int64

    init(result: Int64) {
        this.result = result
    }

    public func value(): Int64 {
        result
    }
}

open class Base<T> {
    public let padding: Int64 = 10
    public let member: I

    init(v: Impl<T>) {
        member = v
    }

    func fromBase(): Int64 {
        member.value()
    }
}

class Sub <: Base<Int64> {
    init(v: Impl<Int64>) {
        super(v)
    }

    func implicitThis(): Int64 {
        member.value()
    }

    func explicitThis(): Int64 {
        this.member.value()
    }
}

class GenericSub<U> <: Base<U> {
    init(v: Impl<U>) {
        super(v)
    }

    func implicitThis(): Int64 {
        member.value()
    }
}

func fromOutside(s: Sub): Int64 {
    s.member.value()
}

main(): Int64 {
    let s = Sub(Impl<Int64>(17))
    if (s.implicitThis() != 17 || s.explicitThis() != 17 || s.fromBase() != 17 || fromOutside(s) != 17) {
        return 1
    }
    if (GenericSub<Int64>(Impl<Int64>(23)).implicitThis() != 23 ||
        GenericSub<String>(Impl<String>(31)).implicitThis() != 31) {
        return 2
    }
    return 0
}
