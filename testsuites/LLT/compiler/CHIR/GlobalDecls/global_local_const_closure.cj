// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O0 %f -o %output
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O2 %f -o %output
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O2 -g %f -o %output
// ASSERT: scan-1 error: global/static variable 'K' is used before initialization during initializing 'vt'
// ASSERT: scan-1 1 error generated, 1 error printed.

// The initialization checker conservatively follows the returned local const closure.
var vt = holder()

const K = 7

func holder(): (Int64) -> Int64 {
    const C = { x: Int64 => x + K }
    return C
}

main(): Int64 {
    println(vt(1))
    return 0
}
