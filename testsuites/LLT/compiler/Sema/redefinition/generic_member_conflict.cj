// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

class C<T> {
    var T: Int64 = 0
}

enum E<T> {
    T(Int64)
}

enum Empty<T> {
    T
}

struct S<T> {
    static let T = 1
}

interface I<T> {
    func T(): Unit
}

class Wrapper<T> {}

extend<T> Wrapper<T> {
    prop T: Int64 { get() { 0 } }
}

main() {}

// ASSERT: scan-6 sema_redefinition
