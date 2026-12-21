// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Generic mut receiver calls explicitly write back to the original field on
// both exits. Specialization may then box the receiver without losing storage.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization %dumpCHIRDebug -Woff all %n.cj
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default6HolderIG_E3runHv" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan GetElementRef(
// ASSERT: scan TryInvoke(Generic-
// ASSERT: scan StoreElementRef(
// ASSERT: scan RaiseException(
// ASSERT: scan-not Box(

interface I {
    mut func bump(): Int64
}

struct S <: I {
    var n: Int64 = 1
    public mut func bump(): Int64 {
        n = n + 1
        n
    }
}

interface Runner {
    func run(): Int64
}

class Holder<T> <: Runner where T <: I {
    var x: T
    init(x: T) {
        this.x = x
    }
    public func run(): Int64 {
        x.bump()
    }
}

func use(): Int64 {
    var r: Runner = Holder(S())
    try {
        r.run()
    } catch (_: Exception) {
        0
    }
}

main() {
    use() - 2
}
