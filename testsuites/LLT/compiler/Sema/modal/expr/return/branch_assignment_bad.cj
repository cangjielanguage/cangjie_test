// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class Box {
    exclave init(this @local!) {}
}

class Holder {
    var field: Option<Box>
    exclave init(this @local!, value: Option<Box> @local!) { field = value }
}

func assign(h: Holder @local!, ext: Box @local!, c: Bool) {
    var inner = Box() @local!
    inner = if (c) { ext } else { inner }
    let result = match (c) {
        case true => inner
        case false => ext
    }
    inner = result
    inner = try { ext } catch (_) { inner }
    h.field = ext
}

main() {}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan-1 "DiagKind": "sema_bad_local_assignment",
// ASSERT: scan "Errors": 4,
