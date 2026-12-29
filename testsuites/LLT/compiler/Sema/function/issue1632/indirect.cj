// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-5 error: the variable qualified by 'inout' cannot be directly or indirectly derived from an instance of a 'class'

@C
func cwrite(p: CPointer<Int32>): Unit { unsafe { p.write(99) } }
struct S {
    var x: Int32 = 1
    // The cycle must not cache relay as safe before the inout in update is seen.
    mut func update(): Unit {
        this.relay(false)
        unsafe { cwrite(inout x) }
    }
    mut func relay(run: Bool): Unit {
        if (run) { update() }
    }
    mut prop forwarded: Int32 {
        get() { x }
        set(v) { this.p = v }
    }
    mut prop p: Int32 {
        get() { x }
        set(_) { update() }
    }
}
extend S {
    mut prop extra: Int32 {
        get() { x }
        set(_) { unsafe { cwrite(inout x) } }
    }
    // The implicit receiver must be tracked just like this.extra.
    mut func writeExtra(): Unit { extra = 5 }
}
class Holder { var s = S() }
main() {
    let h = Holder()
    h.s.p = 5
    h.s.relay(true)
    h.s.p += 1
    h.s.forwarded = 7
    h.s.writeExtra()
}
