// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

@C struct Empty {}
@C struct Mixed {
    var first = Empty()
    var second = Empty()
    var values = VArray<Int64, $2>(repeat: 1)
}
@C func take(_: CPointer<Mixed>): Unit {}

main() {
    var value = Mixed()
    unsafe { take(inout value) }
    0
}
