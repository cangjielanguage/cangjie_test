/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 --disable-reflection %f -o %output 2>&1 | compare %f
// ASSERT: scan-5 error: '@TypeTag' not applicable to global function

@Annotation[target: [AnnotationKind.Type]]
public class TypeTag {
    public const init(code: Int64) {}
}

@Annotation[target: [AnnotationKind.GlobalFunction]]
public class FuncTag {
    public const init(code: Int64) {}
}

const TAG_ID: Int64 = 7

@TypeTag[TAG_ID]
func usingName(): Int64 { 10 }

@TypeTag[3 + 4]
func usingExpr(): Int64 { 20 }

@FuncTag[TAG_ID]
@TypeTag[0]
func mixed(): Int64 { 30 }

@TypeTag[0]
@FuncTag[TAG_ID]
func mixedReverse(): Int64 { 40 }

@TypeTag[0]
func literal(): Int64 { 50 }

main() {
    println("${usingName()},${usingExpr()},${mixed()}")
}
