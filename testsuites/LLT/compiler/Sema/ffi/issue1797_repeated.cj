// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

@C struct Handle {}
@C struct Pair { var lo: Handle = Handle()
                 var hi: Handle = Handle() }
@C func poke(_: CPointer<Pair>): Unit {}

main(): Int64 {
    var p = Pair()
    unsafe { poke(inout p) }
    0
}

// ASSERT: scan-1 error: the expression qualified by 'inout' cannot be of zero-sized type
