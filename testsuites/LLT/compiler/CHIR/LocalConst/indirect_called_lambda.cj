// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

struct Holder {
    const Holder(let f: (Int64) -> Int64) {}
    public const func call(x: Int64): Int64 { f(x) }
}

const func apply(f: (Int64) -> Int64, x: Int64): Int64 { f(x) }
const func applyPair(p: ((Int64) -> Int64, Int64)): Int64 { p[0](p[1]) }
const func applyHolder(h: Holder): Int64 { h.f(1) }

func viaTuple(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const pair = (forward, 0)
    const result = pair[0](1)
    return result
}

func viaConstFunc(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const result = apply(forward, 1)
    return result
}

func viaLambdaParam(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const call = { f: (Int64) -> Int64 => f(1) }
    const result = call(forward)
    return result
}

func viaField(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const holder = Holder(forward)
    const result = holder.f(1)
    return result
}

func viaReturnedClosure(): Int64 {
    const add = { x: Int64 => x + 7 }
    const make = { => { x: Int64 => add(x) } }
    const forward = make()
    const result = forward(1)
    return result
}

func viaNestedCallback(): Int64 {
    const add = { x: Int64 => x + 7 }
    const call = { => apply({ x: Int64 => add(x) }, 1) }
    const result = call()
    return result
}

func viaTupleArg(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const result = applyPair((forward, 1))
    return result
}

func viaStructArg(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const holder = Holder(forward)
    const result = applyHolder(holder)
    return result
}

func viaMemberFunc(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const holder = Holder(forward)
    const result = holder.call(1)
    return result
}

func viaPatternInit(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const (result, zero) = (apply(forward, 1), 0)
    return result + zero
}

func viaLetLambda(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 =>
        let f = { y: Int64 => add(y) }
        f(x)
    }
    const result = forward(1)
    return result
}

func viaLetAlias(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const outer = { x: Int64 =>
        let f = forward
        f(x)
    }
    const result = outer(1)
    return result
}

func viaLocalFunc(): Int64 {
    const add = { x: Int64 => x + 7 }
    const forward = { x: Int64 => add(x) }
    const func g(): Int64 { apply(forward, 1) }
    const result = g()
    return result
}

func viaLocalFuncCapture(): Int64 {
    const add = { x: Int64 => x + 7 }
    const func g(x: Int64): Int64 { add(x) }
    const forward = { x: Int64 => g(x) }
    const result = apply(forward, 1)
    return result
}

func viaPatternBinding(): Int64 {
    const (add, zero) = ({ x: Int64 => x + 7 }, 0)
    const forward = { x: Int64 => add(x) }
    const result = apply(forward, 1)
    return result + zero
}

const globalAdd = { x: Int64 => x + 7 }

func viaGlobalCapture(): Int64 {
    const forward = { x: Int64 => globalAdd(x) }
    const result = forward(1)
    return result
}

func viaOuterCapture(): Int64 {
    const add = { x: Int64 => x + 7 }
    const func inner(): Int64 {
        const forward = { x: Int64 => add(x) }
        const result = forward(1)
        return result
    }
    const result = inner()
    return result
}

main(): Int64 {
    if (viaTuple() != 8) { return 1 }
    if (viaConstFunc() != 8) { return 2 }
    if (viaLambdaParam() != 8) { return 3 }
    if (viaField() != 8) { return 4 }
    if (viaReturnedClosure() != 8) { return 5 }
    if (viaNestedCallback() != 8) { return 6 }
    if (viaTupleArg() != 8) { return 7 }
    if (viaStructArg() != 8) { return 8 }
    if (viaMemberFunc() != 8) { return 9 }
    if (viaPatternInit() != 8) { return 10 }
    if (viaLetLambda() != 8) { return 11 }
    if (viaLetAlias() != 8) { return 12 }
    if (viaLocalFunc() != 8) { return 13 }
    if (viaLocalFuncCapture() != 8) { return 14 }
    if (viaPatternBinding() != 8) { return 15 }
    if (viaGlobalCapture() != 8) { return 16 }
    if (viaOuterCapture() != 8) { return 17 }
    return 0
}
