// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// DEPENDENCE: %n.c
// EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt_chir2hlir %f %cffi-link -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan hfa mixed float pass

@C
public struct Mixed {
    public var a: Float64
    public var b: Float32

    public init(a: Float64, b: Float32) {
        this.a = a
        this.b = b
    }
}

@C
public struct BackwardMixed {
    public var a: Float32
    public var b: Float64

    public init(a: Float32, b: Float64) {
        this.a = a
        this.b = b
    }
}

@C
public struct Homogeneous {
    public var x: Float64
    public var y: Float64

    public init(x: Float64, y: Float64) {
        this.x = x
        this.y = y
    }
}

@C
public struct Nested {
    public var inner: Homogeneous
    public var c: Float32

    public init(inner: Homogeneous, c: Float32) {
        this.inner = inner
        this.c = c
    }
}

foreign func take_mixed(x: Mixed): Float64
foreign func return_mixed(a: Float64, b: Float32): Mixed
foreign func take_backward_mixed(x: BackwardMixed): Float64
foreign func take_hfa(x: Homogeneous): Float64
foreign func return_nested(x: Float64, y: Float64, c: Float32): Nested
foreign func take_nested(x: Nested): Float64

unsafe main(): Int64 {
    var passed = true

    if (take_mixed(Mixed(1.5, 2.5)) != 4.0) {
        println("take_mixed failed")
        passed = false
    }

    let returnedMixed = return_mixed(1.5, 2.5)
    if (returnedMixed.a != 1.5 || returnedMixed.b != Float32(2.5)) {
        println("return_mixed failed")
        passed = false
    }

    if (take_backward_mixed(BackwardMixed(1.5, 2.5)) != 4.0) {
        println("take_backward_mixed failed")
        passed = false
    }

    if (take_hfa(Homogeneous(1.5, 2.5)) != 4.0) {
        println("take_hfa failed")
        passed = false
    }

    let returnedNested = return_nested(1.5, 2.5, 3.5)
    if (returnedNested.inner.x != 1.5 || returnedNested.inner.y != 2.5 ||
        returnedNested.c != Float32(3.5)) {
        println("return_nested failed")
        passed = false
    }

    if (take_nested(Nested(Homogeneous(1.5, 2.5), 3.5)) != 7.5) {
        println("take_nested failed")
        passed = false
    }

    if (passed) {
        println("hfa mixed float pass")
        return 0
    }
    return 1
}
