// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 --disable-reflection %f -o %output 2>&1 | compare %f
// ASSERT: scan-2 error: '@FuncTag' not applicable to type

@Annotation[target: [AnnotationKind.GlobalFunction]]
public class FuncTag {
    public const init(code: Int64) {}
}

const TAG_ID: Int64 = 7

@FuncTag[TAG_ID]
class TaggedClass {}

@FuncTag[3 + 4]
struct TaggedStruct {}

main(): Int64 { 0 }
