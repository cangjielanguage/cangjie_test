// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class Box {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    func read(this @local?): Int64 { value }
}

func captureFunction(): (() -> Int64) @local? {
    let box: Box @local? = Box(1) @local!
    @local? func helper(): Int64 { box.read() }
    return exclave { { => helper() } }
}

func captureVariable(): (() -> Int64) @local? {
    let box: Box @local? = Box(1) @local!
    return exclave { { => box.read() } }
}

func captureInLocalFunction(): (() -> Int64) @local? {
    let box: Box @local? = Box(1) @local!
    @local? func helper(): Int64 { box.read() }
    return exclave {
        @local? func inner(): Int64 { helper() }
        inner
    }
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_cannot_access_local_var_outside_exclave",
// ASSERT: scan "Errors": 3,
