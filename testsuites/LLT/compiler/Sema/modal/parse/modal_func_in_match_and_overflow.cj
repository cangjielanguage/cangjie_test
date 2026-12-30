// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all

class A {}

@OverflowWrapping
@~local
func increment(x: Int64): Int64 {
    return x + 1
}

main() {
    let _ = match (increment(1)) {
        case _ =>
            @~local func identity(x: A@local!) { x }
            identity
    }
}
