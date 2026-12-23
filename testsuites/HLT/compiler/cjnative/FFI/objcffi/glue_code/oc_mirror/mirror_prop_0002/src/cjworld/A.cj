/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
 
package cjworld

import objc.lang.*

@ObjC
public class A <: M {
    public init() {}
    // Distinguish virtual dispatch from a direct read of the Objective-C property.
    public mut override prop a: Int32 {
        get() { 99 }
        set(v) { super.a = v }
    }

    public open func foo() {
        super.a = 2
        println("in cangjie foo, a: ${super.a}")
        super.a = 3
        println("child getter: ${this.a}")
        println("wrapped super, a: ${((super)).a}")
    }
}
