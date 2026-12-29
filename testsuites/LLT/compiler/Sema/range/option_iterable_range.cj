// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

func pick(_: Option<Iterable<Int8>>): Int64 { 8 }
func pick(_: Option<Iterable<Int64>>): Int64 { 64 }

main() {
    let direct: Iterable<Int8> = 1..10
    let wrapped: Option<Iterable<Int8>> = 1..10
    let nested: Option<Option<Iterable<Int8>>> = 1..=9:2
    let wide: Option<Iterable<Int64>> = 1..10
    let narrowRange: Option<Range<Int8>> = 1..10
    let wideRange: Option<Range<Int64>> = 1..10
    if (wrapped.getOrThrow().iterator().next() != direct.iterator().next()) {
        return 1
    }
    if (nested.getOrThrow().getOrThrow().iterator().next().getOrThrow() != 1) {
        return 2
    }
    if (!wide.isSome() || !narrowRange.isSome() || !wideRange.isSome()) {
        return 3
    }
    let small: Range<Int8> = 1..10
    let large: Range<Int64> = 1..10
    if (pick(small) != 8 || pick(large) != 64) {
        return 4
    }
    return 0
}
