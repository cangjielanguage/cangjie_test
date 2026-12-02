// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

class LocalOnly {
    let value = 0
    exclave init(this @local!) {}
}

class C {
    var n = 0
    init() {}
    init(this @local!) {
        exclave {
            n = 0
        }
    }

    func make(this @local!): Int64 {
        let value = LocalOnly()
        value.value
    }
}

func run() {
    exclave {
        C()@local!
    }
}

main(): Int64 {
    run()
    let c = C() @local!
    c.make()
}
