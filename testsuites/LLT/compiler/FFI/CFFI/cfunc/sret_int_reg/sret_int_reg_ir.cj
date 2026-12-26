// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f

// (Linux and x86) ASSERT: regex-auto declare void @c_sret_big16(%"record.test:Big24"* noalias sret(%"record.test:Big24"), i64, i64, i64, i64, %"record.test:Big16"* byval(%"record.test:Big16") align 8, i64)
// (Linux and x86) ASSERT: regex-auto declare i64 @c_nosret_big16(i64, i64, i64, i64, i64, i64, i64)
// (Linux and x86) ASSERT: regex-auto declare void @c_sret_mixed16(%"record.test:Big24"* noalias sret(%"record.test:Big24"), i64, i64, i64, i64, i64, %"record.test:Mixed16"* byval(%"record.test:Mixed16") align 8)
// (Linux and x86) ASSERT: regex-auto declare i64 @c_nosret_mixed16(i64, i64, i64, i64, i64, i64, double)

package test

@C
public struct Big24 {
    public var a: Int64 = 0
    public var b: Int64 = 0
    public var c: Int64 = 0
}

@C
public struct Big16 {
    public var x: Int64 = 100
    public var y: Int64 = 200
}

@C
public struct Mixed16 {
    public var x: Int64 = 77
    public var d: Float64 = 88.0
}

foreign func c_sret_big16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, b16: Big16, a5: Int64): Big24
foreign func c_nosret_big16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, b16: Big16, a5: Int64): Int64
foreign func c_sret_mixed16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, a5: Int64, m: Mixed16): Big24
foreign func c_nosret_mixed16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, a5: Int64, m: Mixed16): Int64

main(): Int64 {
    unsafe {
        c_sret_big16(1, 2, 3, 4, Big16(), 555)
        c_nosret_big16(1, 2, 3, 4, Big16(), 555)
        c_sret_mixed16(1, 2, 3, 4, 5, Mixed16())
        c_nosret_mixed16(1, 2, 3, 4, 5, Mixed16())
    }
    return 0
}
