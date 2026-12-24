// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Box<T> {
    let value: T
    init(x: T) { value = x }
}
type Inner<X> = Box<Array<X>>
type Fixed = Inner<String>
type Outer<Y> = Inner<Y>

main() {
    let _ = Fixed([42])
    let _ = Outer<String>([42])
}

// ASSERT: scan-2 error: cannot convert an integer literal to type 'Struct-String'
