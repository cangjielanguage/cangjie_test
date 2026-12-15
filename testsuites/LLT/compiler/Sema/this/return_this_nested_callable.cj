// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -Woff all -o %output
// EXEC: %run %run_opt %output
// EXEC: %compiler %local %f -Woff all -o %output
// EXEC: %run %run_opt %output

func fail(): Nothing { throw Exception("fail") }

open class C {
    public func withNothing(b: Bool): This {
        if (b) { return fail() }
        this
    }

    func withLambda(b: Bool) {
        if (b) {
            let g = { => return this }
            C()
        } else {
            C()
        }
    }

    func withNestedFunc(b: Bool) {
        if (b) {
            func g() { return this }
            C()
        } else {
            C()
        }
    }

    func returnSelf(b: Bool) {
        if (b) {
            return this
        } else {
            let g = { => return C() }
            func h() { return C() }
            return this
        }
    }
}

class D <: C {}

func who(_: C): String { "gotC" }
func who(_: D): String { "gotD" }

main(): Int64 {
    let d = D()
    if (who(d.withNothing(false)) != "gotD") { return 1 }
    if (who(d.withLambda(true)) != "gotC") { return 1 }
    if (who(d.withLambda(false)) != "gotC") { return 1 }
    if (who(d.withNestedFunc(true)) != "gotC") { return 1 }
    if (who(d.withNestedFunc(false)) != "gotC") { return 1 }
    if (who(d.returnSelf(true)) != "gotD") { return 1 }
    if (who(d.returnSelf(false)) != "gotD") { return 1 }
    return 0
}
