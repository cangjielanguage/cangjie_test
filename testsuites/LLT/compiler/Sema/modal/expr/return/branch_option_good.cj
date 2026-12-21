// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

class Box {
    exclave init(this @local!) {}
}

class Holder {
    var field: Option<Box>
    exclave init(this @local!, value: Option<Box> @local!) { field = value }
}

func same(ext: Option<Box> @local!): Option<Box> @local? { ext }

func assign(h: Holder @local!, ext: Option<Box> @local!, c: Bool) {
    h.field = ext
    var inner = Box() @local!
    inner = if (c) { inner } else { Box() @local! }
    let result: Option<Box> @local! = inner
}

func copyIf(c: Bool): Option<Int64> @local? { return if (c) { 1 } else { 2 } }
func copyMatch(c: Bool): Option<Int64> @local? {
    match (c) {
        case true => 3
        case false => 4
    }
}
func copyTry(): Option<Int64> @local? { try { 5 } catch (_) { 6 } }

main() {
    let value: Option<Box> @local! = Box() @local!
    let h = Holder(value) @local!
    assign(h, value, true)
    same(value)
    if ((copyIf(false) ?? 0) != 2 || (copyMatch(true) ?? 0) != 3 || (copyTry() ?? 0) != 5) {
        return 1
    }
    0
}
