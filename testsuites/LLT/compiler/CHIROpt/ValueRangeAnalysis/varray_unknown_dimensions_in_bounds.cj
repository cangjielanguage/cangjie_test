// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Unknown dimensions must not cause false errors or lose runtime bounds checks.
// EXEC: %compiler -O0 --fno-chir-function-inlining -Woff unused %f -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler -O2 --fno-chir-function-inlining -Woff unused %f -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler -O2 -g --fno-chir-function-inlining -Woff unused %f -o %output
// EXEC: %run %run_opt %output %run_args

func read2(values: VArray<VArray<Int64, $2>, $2>, outer: Int64, choose: Bool): Int64 {
    let inner: Int64 = if (choose) { 1 } else { 0 }
    return values[outer][inner]
}

func read3(values: VArray<VArray<VArray<Int64, $2>, $3>, $2>, outer: Int64, middle: Int64,
    choose: Bool): Int64 {
    let inner: Int64 = if (choose) { 1 } else { 0 }
    return values[outer][middle][inner]
}

func caughtRead(values: VArray<VArray<Int64, $2>, $2>, outer: Int64, choose: Bool): Int64 {
    let inner: Int64 = if (choose) { 1 } else { 0 }
    try {
        return values[outer][inner]
    } catch (_: IndexOutOfBoundsException) {
        return -1
    }
}

func caughtPartial(values: VArray<VArray<Int64, $2>, $2>, outer: Int64, choose: Bool): Int64 {
    // A range that overlaps the valid bounds must retain its runtime check.
    let inner: Int64 = if (choose) { 2 } else { 1 }
    try {
        return values[outer][inner]
    } catch (_: IndexOutOfBoundsException) {
        return -1
    }
}

main() {
    let grid: VArray<VArray<Int64, $2>, $2> = [[10, 20], [30, 40]]
    let cube: VArray<VArray<VArray<Int64, $2>, $3>, $2> =
        [[[1, 2], [3, 4], [5, 6]], [[7, 8], [9, 10], [11, 12]]]
    if (read2(grid, 0, false) != 10 || read2(grid, 1, true) != 40) { return 1 }
    if (read3(cube, 0, 0, false) != 1 || read3(cube, 1, 2, true) != 12) { return 2 }
    if (caughtRead(grid, 0, false) != 10 || caughtRead(grid, 1, true) != 40) { return 3 }
    if (caughtRead(grid, -1, false) != -1 || caughtRead(grid, 2, true) != -1) { return 4 }
    if (caughtPartial(grid, 0, false) != 20 || caughtPartial(grid, 1, true) != -1) { return 5 }
    var caught = 0
    try { read2(grid, -1, false) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    try { read2(grid, 2, true) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    try { read3(cube, -1, 0, false) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    try { read3(cube, 2, 0, true) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    try { read3(cube, 0, -1, false) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    try { read3(cube, 0, 3, true) } catch (_: IndexOutOfBoundsException) { caught += 1 }
    if (caught != 6) { return 6 }
    return 0
}
