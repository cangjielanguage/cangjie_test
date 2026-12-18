// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

struct Local {
    init(this @local!) { exclave {} }
}

func test<T>(): Unit where T <: ForeignRuntime<T> {
    // The Extern constructor supports @~local. Dynamic calls on its result take no postfix mode.
    let h = Extern<T>(1) @~local
    h(1)
    h.foo(1)
    h[0](1)
    h(1)(2)
}

main() {
    let _ = Local() @local!
}
