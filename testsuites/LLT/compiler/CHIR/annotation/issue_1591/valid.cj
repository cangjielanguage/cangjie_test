/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 --disable-reflection %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full 10,20,30\n

@Annotation[target: [AnnotationKind.GlobalFunction]]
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

main() {
    println("${usingName()},${usingExpr()},${mixed()}")
}
