// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 模态浮点值（Float16/32/64 带 local?/local! 模态）做浮点→整型显式转换时，
// codegen 取溢出边界表（G_FLOAT2INT_BOUND_MAP）的键必须与模态无关。
// 历史缺陷：Type::ToString() 会追加 " @local?"，键于是变成 "Float64 @local?Int64"，
// unordered_map::at 抛 std::out_of_range —— -O0 下 codegen 任务跑在 TaskQueue 工作线程里，
// 异常被 packaged_task 吞掉，落盘出缺终结符的残缺模块（label %lower.bound.ok 没有 terminator），
// -O1/-O2 下整包单模块内联执行，异常逃出 main 导致 _Map_base::at 的 ICE。
// 本用例同时锁定四件事：
// 1) local?/local! 局部变量、模态形参、模态实例成员三条取值路径都能正常编译；
// 2) 转换按向零截断（5.9 -> 5、-5.9 -> -5）；
// 3) 越界 / NaN / Inf 仍然抛异常，去模态不能顺手把 range check 丢掉；
// 4) -O0 与 -O2 两条 codegen 调度路径都覆盖（-O0 走 TaskQueue 并发，-O2 走单模块内联）。
// 注：issue 3597 的 local 数组取元素写法与本用例第 4 条同属"元素/成员类型带模态"路径，
// 该写法依赖 std.modal 的 local 数组下标重载，这里用同构的 struct 成员覆盖。

// LEVEL: 0
// EXEC: %compiler %local %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local %cmp_opt %enableO2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

struct Point {
    let x: Float64

    init(x: Float64) {
        this.x = x
    }
}

func castParam(d: Float64 @ local?): Int64 {
    return Int64(d)
}

func toInt64OrNone(d: Float64 @ local?): Option<Int64> {
    try {
        let res = Int64(d)
        return Some(res)
    } catch (e: Exception) {
        return None
    }
}

main(): Int64 {
    // 1) local? / local! 局部变量的转换与向零截断
    let a: Float64 @ local? = 5.9
    let b: Float64 @ local? = -5.9
    let c: Float64 @ local! = 7.2
    if (Int64(a) != 5) {
        return 1
    }
    if (Int64(b) != -5) {
        return 2
    }
    if (Int32(c) != 7) {
        return 3
    }

    // 2) 窄目标类型、Float16/Float32 源、IntNative 目标
    let d: Float16 @ local? = 3.5
    let e: Float32 @ local! = 4.8
    if (Int8(d) != 3) {
        return 4
    }
    if (UInt8(e) != 4) {
        return 5
    }
    if (IntNative(a) != 5) {
        return 6
    }

    // 3) 模态形参：形参类型本身带模态，转换发生在被调函数内
    if (castParam(9.7) != 9) {
        return 7
    }

    // 4) 模态实例的成员：成员类型随实例模态取到 Float64 @local?
    let p: Point @ local? = Point(11.8)
    if (Int64(p.x) != 11) {
        return 8
    }

    // 5) 越界 / NaN / Inf 仍然抛异常
    if (toInt64OrNone(1e30).isSome()) {
        return 9
    }
    if (toInt64OrNone(-1e30).isSome()) {
        return 10
    }
    if (toInt64OrNone(0.0 / 0.0).isSome()) {
        return 11
    }
    if (toInt64OrNone(1.0 / 0.0).isSome()) {
        return 12
    }
    return 0
}
