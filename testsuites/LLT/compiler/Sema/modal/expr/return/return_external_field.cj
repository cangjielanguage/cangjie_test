// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
open class C {
    let a: String
    exclave init(this @local!, v: String @local!) {
        a = v
    }

    func foo(this @local!): String @local! {
        a
    }
    func bar(this @local!): String @local! {
        this.a
    }
    func self(this @local!): C @local! {
        this
    }
    exclave func fieldInExclave(this @local!): String @local! {
        a
    }
}

class D <: C {
    exclave init(this @local!, v: String @local!) {
        super(v)
    }
    func inherited(this @local!): String @local! {
        super.a
    }
}

func parameterField(c: C @local!): String @local! {
    c.a
}

func tupleElement(t: (String, Int64) @local!): String @local! {
    t[0]
}

struct S { var n: Int64 = 0 }

func varrayElement(v: VArray<S, $1> @local!): S @local! {
    v[0]
}

main() {}
