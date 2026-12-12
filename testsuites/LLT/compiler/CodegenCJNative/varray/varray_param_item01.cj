// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE: %compiler %cmp_opt -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt %enableO2 -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// EXEC-PIPE: %compiler %cmp_opt %enableO2 %disableFuncInlining -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

// `VArray<T, $N>(repeat: x)` is a CHIR `VArrayBuilder(size, item, initFunc)`.
// The builder is initialized by `item` when `initFunc` is a null constant, and
// by `initFunc` when `item` is a null constant. CodeGen used to decide by
// casting `item` to a local variable and only the release build skipped that
// cast's null check, so a `repeat:` value that stays a parameter (a function,
// member function or lambda parameter) was taken for a null item and sent down
// the initializer path with a null `initFunc`: the generated code loaded a
// function pointer from a null address and called an empty closure with an
// empty TypeInfo, which crashes at run time.
//
// -O0 keeps the value a parameter, so it is the direct signal. -O2 alone
// covers only part of it: CHIR inlining moves every case but `fromWideParam`
// into `main`, where the repeat value is the local `d` - checked with
// --dump-chir, not assumed. The third run keeps -O2 but disables CHIR function
// inlining, so every case reaches CodeGen with a parameter at the optimization
// level the issue asks for.
// Element types covered: Int64 and a struct. Every case is compared against a
// scalar expectation so a wrong initial value cannot pass silently.

struct Pair {
    var a: Int64
    var b: Int64
    init(a: Int64, b: Int64) {
        this.a = a
        this.b = b
    }
}

class Holder {
    var base: Int64
    init(base: Int64) {
        this.base = base
    }

    func fromParam(d: Int64): Int64 {
        let big = VArray<Int64, $4>(repeat: d)
        big[2]
    }

    static func fromParamStatic(d: Int64): Int64 {
        // `d` is the parameter itself; `d + 1` is a computed local, so one function covers both item shapes.
        let direct = VArray<Int64, $3>(repeat: d)
        let computed = VArray<Int64, $3>(repeat: d + 1)
        direct[1] + computed[1]
    }
}

func fromParam(d: Int64): Int64 {
    let big = VArray<Int64, $4>(repeat: d)
    big[2]
}

func fromSingleParam(d: Int64): Int64 {
    let big = VArray<Int64, $1>(repeat: d)
    big[0]
}

func fromWideParam(d: Int64): Int64 {
    let big = VArray<Int64, $128>(repeat: d)
    var sum = 0
    for (i in 0..128) {
        sum += big[i]
    }
    sum
}

func fromStructParam(p: Pair): Int64 {
    let big = VArray<Pair, $4>(repeat: p)
    big[3].a * 10 + big[3].b
}

func fromLambdaParam(d: Int64): Int64 {
    let build = { d: Int64 =>
        let big = VArray<Int64, $4>(repeat: d)
        big[2]
    }
    build(d)
}

// The initializer path must stay on initFunc: a capturing closure is still a
// lambda initializer, not an item.
func fromCapturingLambda(base: Int64): Int64 {
    let big = VArray<Int64, $4>({ i => base + i })
    big[0] + big[3]
}

main(args: Array<String>): Int64 {
    let d = 9 + args.size
    let holder = Holder(3)
    let p = Pair(d, d + 1)
    let expectedWide = d * 128
    let expectedStruct = d * 10 + d + 1
    var failed = 0

    let cases = [
        ("function parameter", fromParam(d), d),
        ("single element", fromSingleParam(d), d),
        ("wide VArray", fromWideParam(d), expectedWide),
        ("struct parameter", fromStructParam(p), expectedStruct),
        ("member function parameter", holder.fromParam(d), d),
        ("static member function parameter", Holder.fromParamStatic(d), 2 * d + 1),
        ("lambda parameter", fromLambdaParam(d), d),
        ("capturing lambda initializer", fromCapturingLambda(d), 2 * d + 3)
    ]
    for ((name, actual, expected) in cases) {
        if (actual != expected) {
            println("FAIL ${name}: got ${actual}, expected ${expected}")
            failed += 1
        }
    }
    if (failed != 0) {
        println("failed ${failed} cases")
        return 1
    }
    println("VArray repeat: works with parameter initial values")
    return 0
}
