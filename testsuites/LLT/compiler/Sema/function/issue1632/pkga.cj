// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pkga
@C func setValue(p: CPointer<Int32>): Unit { unsafe { p.write(77) } }
public struct S {
    public var x: Int32 = 1
    public init() {}
    public mut prop p: Int32 {
        get() { x }
        set(_) { unsafe { setValue(inout x) } }
    }
    public mut prop indirect: Int32 {
        get() { x }
        set(_) { this.nonFrozenInout() }
    }
    public mut func localOnly() {
        var local = S()
        unsafe { setValue(inout local.x) }
        local.nonFrozenInout()
        x = local.x
    }
    public mut func nonFrozenInout() { unsafe { setValue(inout x) } }
    @Frozen public mut func frozenInout() { unsafe { setValue(inout x) } }
    public mut func explicitField() { unsafe { setValue(inout this.x) } }
}
