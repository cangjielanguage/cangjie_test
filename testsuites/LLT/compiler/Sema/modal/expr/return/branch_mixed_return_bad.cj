// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json --error-count-limit=all 2>&1

class Box {
    exclave init(this @local!) {}
}

func mixedIf(ext: Box @local!, c: Bool): Box @local? {
    let inner = Box() @local!
    return if (c) { ext } else { inner }
}

func mixedMatch(ext: Box @local!, c: Bool): Box @local? {
    let inner = Box() @local!
    match (c) {
        case true => inner
        case false => ext
    }
}

func mixedTry(ext: Box @local!, c: Bool): Box @local? {
    let inner = Box() @local!
    return try {
        if (c) { throw Exception() }
        ext
    } catch (_) { inner }
}

func nested(ext: Box @local!, c: Bool): Box @local? {
    let inner = Box() @local!
    return (if (c) { ext } else { try { inner } catch (_) { ext } })
}

func boxedIf(ext: Box @local!, c: Bool): Option<Box> @local? {
    let inner = Box() @local!
    return if (c) { ext } else { inner }
}

func boxedMatch(ext: Box @local!, c: Bool): Option<Box> @local? {
    let inner = Box() @local!
    match (c) {
        case true => inner
        case false => ext
    }
}

func boxedTry(ext: Box @local!): Option<Box> @local? {
    let inner = Box() @local!
    return try { ext } catch (_) { inner }
}

func boxedParam(ext: Box @local!): Option<Box> @local? { ext }
func boxedAgain(ext: Option<Box> @local!): Option<Option<Box>> @local? { return ext }

main() {}

// ASSERT: scan-9 "DiagKind": "sema_internal_local_half_return",
// ASSERT: scan "Errors": 9,
