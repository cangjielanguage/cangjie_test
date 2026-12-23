// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %diag_json %f -o %output 2>&1 | compare %f

interface Eq<T> {}
class Box<X> where X <: Eq<X> {}

extend<U> Box<U> <: Eq<Box<U>> {}

extend<T> Box<Box<T>> {
    func probe(): Int64 { 1 }
}

main() {}

// ASSERT: scan-1 sema_generic_type_argument_not_match_constraint
// ASSERT: scan "Errors": 1,
