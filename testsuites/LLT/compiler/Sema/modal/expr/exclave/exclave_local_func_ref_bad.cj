// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// https://gitcode.com/Cangjie/cangjie_compiler/issues/1508
// A local function is a closure, so a @local? local function declared outside an
// exclave must not be referred to from inside the exclave, just like a local var.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class Box {
    var arr: Array<Int64>
    exclave init(this @ local!, arr: Array<Int64> @ local!) { this.arr = arr }
}

func makeDangling(): (() -> Int64) @ local? {
    let internalBox: Box @ local? = Box(Array<Int64>(10, repeat: 999) @ local!) @ local!
    @local? func helper(): Int64 {
        internalBox.arr[0]
    }
    return exclave {
        helper
    }
}

main() {}

// ASSERT: scan-1 "DiagKind": "sema_cannot_access_local_var_outside_exclave",
// ASSERT: scan "Errors": 1,
