// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %f %diag_json 2>&1

interface I {
    func g(): Int64 { 1 }
    prop value: Int64 { get() { 2 } }

    mut func inInterface(): Int64 {
        let f = { => g() }
        func read(): Int64 { value }
        f() + read()
    }
}

struct S <: I {
    mut func direct(): Int64 {
        let f = { => g() }
        func read(): Int64 { value }
        f() + read()
    }
}

struct T {}

extend T <: I {
    mut func extended(): Int64 {
        let f = { => g() }
        func read(): Int64 { value }
        f() + read()
    }
}

main() {
    var s = S()
    var t = T()
    s.direct() + t.extended()
}

// ASSERT: scan-6 "DiagKind": "sema_capture_this_or_instance_field_in_func",
// ASSERT: scan "Message": "'g' cannot be captured in the mutable function 'inInterface'",
// ASSERT: scan "Message": "'value' cannot be captured in the mutable function 'inInterface'",
// ASSERT: scan "Message": "'g' cannot be captured in the mutable function 'direct'",
// ASSERT: scan "Message": "'value' cannot be captured in the mutable function 'direct'",
// ASSERT: scan "Message": "'g' cannot be captured in the mutable function 'extended'",
// ASSERT: scan "Message": "'value' cannot be captured in the mutable function 'extended'",
// ASSERT: scan "Errors": 6,
