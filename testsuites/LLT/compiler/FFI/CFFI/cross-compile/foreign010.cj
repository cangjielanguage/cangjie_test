// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// EXEC: %rmdir mockmodule

// (Linux and x86) EXEC: %mkdir mockmodule/modules/linux_aarch64_cjnative
// (Linux and x86) EXEC: %cpdir $CANGJIE_HOME/modules/linux_x86_64_cjnative/* mockmodule/modules/linux_aarch64_cjnative
// (Linux and x86) EXEC-PIPE-0: CANGJIE_HOME=./mockmodule %frontendCompiler %dump-ir --dump-to-screen --target=aarch64-linux-gnu %f -o %n.%middle 2>&1 | compare %f

// (Linux) ASSERT: regex-auto declare [2 x i64] @take_mixed([2 x i64])
// (Linux) ASSERT: regex-not \[2 x double\] @take_mixed
// (Linux) ASSERT: regex-auto declare [2 x i64] @take_backward_mixed([2 x i64])
// (Linux) ASSERT: regex-not \[2 x double\] @take_backward_mixed
// (Linux) ASSERT: regex-auto declare [2 x double] @take_hfa([2 x double])
// (Linux) ASSERT: regex-auto declare void @take_nested(
// (Linux) ASSERT: regex-auto sret(%"record.test:Nested")
// (Linux) ASSERT: regex-not \[3 x double\] @take_nested

package test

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

foreign func take_mixed(x: Mixed): Mixed
foreign func take_backward_mixed(x: BackwardMixed): BackwardMixed
foreign func take_hfa(x: Homogeneous): Homogeneous
foreign func take_nested(x: Nested): Nested

main(): Int64 {
    unsafe {
        take_mixed(Mixed(1.0, 2.0))
        take_backward_mixed(BackwardMixed(1.0, 2.0))
        take_hfa(Homogeneous(1.0, 2.0))
        take_nested(Nested(Homogeneous(1.0, 2.0), 3.0))
    }
    return 0
}
