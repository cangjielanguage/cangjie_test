// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Continue past multiple unknown dimensions and diagnose a negative index range.
// EXEC: %compiler -O0 --fno-chir-function-inlining -Woff unused %f -o %output
// EXEC-PIPE-1: %compiler -O2 --fno-chir-function-inlining %noColor -Woff unused %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g --fno-chir-function-inlining %noColor -Woff unused %f -o %output 2>&1 | compare %f
// ASSERT: scan error: array index is out of bounds
// ASSERT: scan range of index 2 is (|>=-2,<=-1|), however the size of varray is 2
// ASSERT: scan 1 error generated, 1 error printed.
// ASSERT: scan-not Internal error
// ASSERT: scan-not core dumped

func read(values: VArray<VArray<VArray<Int64, $2>, $3>, $1>, outer: Int64, middle: Int64,
    choose: Bool): Int64 {
    let inner: Int64 = if (choose) { -2 } else { -1 }
    return values[outer][middle][inner]
}

main(args: Array<String>) {
    let values: VArray<VArray<VArray<Int64, $2>, $3>, $1> = [[[1, 2], [3, 4], [5, 6]]]
    println(read(values, args.size, args.size, args.size > 1))
}
