// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

extend String {
    mut func change() {}
}

extend<T> Range<T> {
    mut func change() {}
}

interface I {
    mut func f(): Int64
}

extend String <: I {
    public mut func f(): Int64 { this.size }
    public mut func f(n: Int64): Int64 { n }
}

extend<T> Range<T> <: I {
    public func f(): Int64 { 1 }
}

main() {}

// ASSERT: scan "DiagKind": "sema_incompatible_mut_modifier_between_struct_and_interface",
// ASSERT: scan-3 "DiagKind": "sema_invalid_mut_modifier_extend_of_struct",
// ASSERT: scan "Errors": 4,
