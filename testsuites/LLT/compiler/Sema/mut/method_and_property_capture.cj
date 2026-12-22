// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %f %diag_json 2>&1

struct S {
    var x: Int64 = 0

    func getX(): Int64 { x }

    mut func captureMethod(): Unit {
        let f = { => getX }
        func nested(): () -> Int64 { getX }
    }

    mut prop value: Int64 {
        get() { x }
        set(v) { x = v }
    }

    mut func writeProperty(): Unit {
        let assign = { => value = 1 }
        let add = { => value += 1 }
        let increment = { => value++ }
    }
}

main() {}

// ASSERT: scan-5 "DiagKind": "sema_capture_this_or_instance_field_in_func",
// ASSERT: scan-2 "Message": "'getX' cannot be captured in the mutable function 'captureMethod'",
// ASSERT: scan-3 "Message": "'value' cannot be captured in the mutable function 'writeProperty'",
// ASSERT: scan "Errors": 5,
