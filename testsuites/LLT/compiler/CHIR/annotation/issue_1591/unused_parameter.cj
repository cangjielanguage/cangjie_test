// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 --disable-reflection %f -o %output 2>&1 | compare %f
// ASSERT: scan-2 error: '@FuncTag' not applicable to parameter

@Annotation[target: [AnnotationKind.GlobalFunction]]
public class FuncTag {
    public const init(code: Int64) {}
}

const TAG_ID: Int64 = 7

// Neither function has a function-level annotation or a call site.
func unusedName(@FuncTag[TAG_ID] value: Int64): Int64 { value }
func unusedExpr(@FuncTag[3 + 4] value: Int64): Int64 { value }

main(): Int64 { 0 }
