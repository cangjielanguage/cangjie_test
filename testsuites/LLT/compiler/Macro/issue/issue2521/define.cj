// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

macro package define

internal import std.ast.{Tokens, FuncDecl, DiagReportLevel, diagReport, parseDecl}

public macro Id(input: Tokens): Tokens {
    return input
}

public macro CheckTwoConstraints(input: Tokens): Tokens {
    match (parseDecl(input) as FuncDecl) {
        case Some(fd) =>
            if (fd.genericConstraint.size != 2) {
                diagReport(DiagReportLevel.ERROR, input,
                    "expected 2 generic constraints, got ${fd.genericConstraint.size}", "")
            }
        case None =>
            diagReport(DiagReportLevel.ERROR, input, "expected a function declaration", "")
    }
    return input
}
