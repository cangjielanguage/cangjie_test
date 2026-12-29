// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

@C func take(p: CPointer<Unit>): Unit {}
main(): Int64 {
    var arr: VArray<Unit, $2> = [(), ()]
    unsafe { take(inout arr) }
    0
}

// ASSERT: scan-1 error: the expression qualified by 'inout' cannot be of zero-sized type
