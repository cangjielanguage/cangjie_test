// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o refinement_o0
// RUN-EXEC-PIPE-0: %run refinement_o0
// EXEC: %compiler %cmp_opt %enableO2 %f -o refinement_o2
// RUN-EXEC-PIPE-0: %run refinement_o2

enum Printable <: ToString {
    Empty | Value(String)

    public override func toString(): String {
        match (this) {
            case Empty => "empty"
            case Value(text) => text
        }
    }
}

func render<T>(value: T): String where T <: ToString {
    let builder = StringBuilder()
    // append<T> contains primitive type patterns. After instantiation for Printable,
    // the casts in those unreachable branches must remain valid in RAW CHIR.
    builder.append(value)
    return builder.toString()
}

func renderPrintable(value: Printable): String {
    let builder = StringBuilder()
    builder.append(value)
    return builder.toString()
}

main() {
    if (render(Printable.Empty) != "empty") { return 1 }
    if (render(Printable.Value("payload")) != "payload") { return 2 }
    if (render(-42) != "-42") { return 3 }
    if (render(r'中') != "中") { return 4 }
    if (render(true) != "true") { return 5 }
    if (renderPrintable(Printable.Empty) != "empty") { return 6 }
    if (renderPrintable(Printable.Value("payload")) != "payload") { return 7 }
    return 0
}
