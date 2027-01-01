// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %compiler %cmp_opt %emitOptCHIR %f

@Annotation[target: [Type]]
public class `Tag` {
    public const init() {}
}

@`Tag`
public class Raw {}

@Tag
public class Plain {}

main() { 0 }
