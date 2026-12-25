// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// (Linux and x86) EXEC: %rmdir mockmodule
// (Linux and x86) EXEC: %mkdir mockmodule/modules/linux_aarch64_cjnative
// (Linux and x86) EXEC: %cpdir $CANGJIE_HOME/modules/linux_x86_64_cjnative/* mockmodule/modules/linux_aarch64_cjnative
// (Linux and x86) EXEC-PIPE-0: CANGJIE_HOME=./mockmodule %frontendCompiler %dump-ir --dump-to-screen --target=aarch64-linux-gnu %f -o %n.%middle 2>&1 | compare %f
// (Linux and arm) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen --target=aarch64-linux-gnu %f -o %n.%middle 2>&1 | compare %f
// (Linux and (x86 or arm)) ASSERT: regex-auto call double @sum_vec3d([3 x double] noundef
// (Linux and (x86 or arm)) ASSERT: regex-auto call [3 x double] @make_vec3d()
// (Linux and (x86 or arm)) ASSERT: regex-auto call [4 x float] @round_trip_vec4f([4 x float] noundef
// (Linux and (x86 or arm)) ASSERT: regex-auto call double @sum_vec5d(%"record.test:Vec5d"*
// (Linux and (x86 or arm)) ASSERT: regex-auto call i64 @sum_int3(%"record.test:Int3"*
// (Linux and (x86 or arm)) ASSERT: regex-auto call double @sum_zero_arr([2 x i64] noundef
// (Linux and (x86 or arm)) ASSERT: regex-auto declare double @sum_vec3d([3 x double])
// (Linux and (x86 or arm)) ASSERT: regex-auto declare [3 x double] @make_vec3d()
// (Linux and (x86 or arm)) ASSERT: regex-auto declare [4 x float] @round_trip_vec4f([4 x float])
// (Linux and (x86 or arm)) ASSERT: regex-auto declare double @sum_vec5d(%"record.test:Vec5d"*)
// (Linux and (x86 or arm)) ASSERT: regex-auto declare i64 @sum_int3(%"record.test:Int3"*)
// (Linux and (x86 or arm)) ASSERT: regex-auto declare double @sum_zero_arr([2 x i64], i64, i64)
// (Linux and (x86 or arm)) ASSERT: regex-not @sum_vec5d\(\[5 x double\]
// (Linux and (x86 or arm)) ASSERT: regex-not @sum_int3\(\[3 x i64\]
// (Linux and (x86 or arm)) ASSERT: regex-not @sum_zero_arr\(\[2 x double\]

package test

@C
struct Vec3d {
    var v: VArray<Float64, $3> = [1.5, 2.5, 3.5]
}

@C
struct Pair {
    var v: VArray<Float32, $2> = [1.0, 2.0]
}

@C
struct Vec4f {
    var first: Pair = Pair()
    var second: Pair = Pair()
}

@C
struct Vec5d {
    var v: VArray<Float64, $5> = [1.0, 2.0, 3.0, 4.0, 5.0]
}

@C
struct Int3 {
    var v: VArray<Int64, $3> = [10, 20, 30]
}

@C
struct ZeroArr {
    var a: VArray<Float64, $1> = [1.0]
    var z: VArray<Float64, $0> = []
    var b: Float64 = 2.0
}

foreign func sum_vec3d(x: Vec3d): Float64
foreign func make_vec3d(): Vec3d
foreign func round_trip_vec4f(x: Vec4f): Vec4f
foreign func sum_vec5d(x: Vec5d): Float64
foreign func sum_int3(x: Int3): Int64
foreign func sum_zero_arr(s: ZeroArr, x: UInt64, y: UInt64): Float64

main(): Int64 {
    unsafe {
        sum_vec3d(Vec3d())
        let vec = make_vec3d()
        sum_vec3d(vec)
        round_trip_vec4f(Vec4f())
        sum_vec5d(Vec5d())
        sum_int3(Int3())
        sum_zero_arr(ZeroArr(), 10.0.toBits(), 20.0.toBits())
    }
    return 0
}
