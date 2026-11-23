// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %diag_json %f -o %output
// EXEC: %run %run_opt %output %run_args

func g10<T>(x: Int64, f: T): Int64 { return 7 }

func optional<T>(f: ?T): ?T { f }

func same<T>(x: T, h: T): T { h }

func identity(i: Int64): Int64 { i }

func choose<T>(x: Int64, f: T): Int64 { 7 }
func choose(x: Int64, f: () -> Unit): Int64 { 1 }

func chooseOptional<T>(x: Int64, f: T): Int64 { 9 }
func chooseOptional(x: Int64, f: ?() -> Unit): Int64 { 2 }

main(): Int64 {
    let c = g10<(Int64) -> Int64>(1) { i: Int64 => i }
    let d = g10(1) { i: Int64 => i }
    let h = same(identity) { i: Int64 => i + 1 }
    let e = choose(1) { i: Int64 => i }
    if (choose(1) { => () } != 1) {
        return 1
    }
    if (chooseOptional(1) { => () } != 2) {
        return 2
    }
    let f = optional { i: Int64 => i + 1 }
    let g = optional<(Int64) -> Int64> { i => i + 1 }
    let nested = optional<?(Int64) -> Int64> { i => i + 1 }
    let some = Some { i: Int64 => i + 1 }
    return c + d + h(1) + e + f.getOrThrow()(1) + g.getOrThrow()(1) +
        nested.getOrThrow().getOrThrow()(1) + some.getOrThrow()(1) - 31
}
