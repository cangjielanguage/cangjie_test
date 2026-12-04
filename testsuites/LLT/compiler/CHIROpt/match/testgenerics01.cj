// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %enableO2 %n.cj
// RUN-EXEC-PIPE-0: %run main 2>&1 | compare %f
// ASSERT: scan Two

public class A<T> {
    let box: Box<Option<T>> = Box(Option<T>.None)
    public func foo() {
        if (let Option.Some(_) <- this.box.value) {
            println("One")
        } else {
            println("Two")
        }
    }
}

main() {
    var a = A<Int64>()
    a.foo()
}
