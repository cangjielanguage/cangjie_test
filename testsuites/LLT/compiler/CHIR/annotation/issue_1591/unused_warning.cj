// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 --disable-reflection %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 unused function:'annotatedUnused'
// ASSERT: scan-1 unused function:'parameterUnused'

@Annotation[target: [AnnotationKind.GlobalFunction, AnnotationKind.Parameter]]
public class Tag {
    public const init(code: Int64) {}
}

const TAG_ID: Int64 = 7

@Tag[TAG_ID]
func annotatedUnused(): Int64 { 1 }
func parameterUnused(@Tag[TAG_ID] value: Int64): Int64 { value }

main(): Int64 { 0 }
