// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

@C struct Handle {}
@C struct VA { var arr: VArray<Handle, $2> = VArray<Handle, $2>(repeat: Handle()) }
@C func poke(_: CPointer<VA>): Unit {}

main(): Int64 {
    var x = VA()
    unsafe { poke(inout x) }
    0
}

// ASSERT: scan-1 error: the expression qualified by 'inout' cannot be of zero-sized type
