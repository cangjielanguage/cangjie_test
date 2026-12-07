// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

class C { var v: Int64 = 0 }

func f(cb!: (C @local!) -> Unit = { c: C @local! => let v = c.v }) {}

main() {}
