// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json %f -o %output

interface WithDefault {
    prop value: Int64 {
        get() {
            1
        }
    }
}

open class Base {}

extend Base <: WithDefault {
    public static prop count: Int64 {
        get() {
            1
        }
    }
}

class Derived <: Base {
    public prop value: Int64 {
        get() {
            2
        }
    }

    public static prop count: Int64 {
        get() {
            2
        }
    }
}

main() {}

// ASSERT: scan-2 "DiagKind": "sema_extend_function_cannot_overridden"
// ASSERT: scan "Errors": 2,
