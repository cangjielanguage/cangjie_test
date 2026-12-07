// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %diag_json %f -o %output
// EXEC: %run %run_opt %output %run_args

class GenericRunner<T> {
    operator func ()(callback: T): T {
        callback
    }
}

class OptionalGenericRunner<T> {
    operator func ()(callback: ?T): ?T {
        callback
    }
}

main(): Int64 {
    let generic = GenericRunner<(Int64) -> Int64>()
    if ((generic { x => x + 1 })(10) != 11) { return 1 }
    let genericOption = GenericRunner<?(Int64) -> Int64>()
    if ((genericOption { x => x + 1 }).getOrThrow()(10) != 11) { return 2 }
    let optional = OptionalGenericRunner<(Int64) -> Int64>()
    if ((optional { x => x + 1 }).getOrThrow()(10) != 11) { return 3 }
    let nested = OptionalGenericRunner<?(Int64) -> Int64>()
    if ((nested { x => x + 1 }).getOrThrow().getOrThrow()(10) != 11) { return 4 }
    return 0
}
