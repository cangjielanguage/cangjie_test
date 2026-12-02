// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

class C {}

func inferArray(x: C @local!) {
    let result = [x]
    let widened: Array<C> @local? = result
}

func inferTuple(x: C @local!) {
    let result = (x, x)
    let widened: (C, C) @local? = result
}

main() {}
