// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt --experimental --output-type=chir %f -o %output

struct Box<T> {
    public var value: Int64 = 7
}

func make<T>(): VArray<Box<T>, $2> {
    [Box<T>(), Box<T>()]
}

main(): Int64 {
    let result: VArray<Box<Int64>, $2> = make<Int64>()
    if (result[0].value + result[1].value != 14) { return 1 }
    0
}
