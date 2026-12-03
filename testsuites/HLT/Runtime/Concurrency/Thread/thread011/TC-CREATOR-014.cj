/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-014 deep call chain crash: per-frame full enumeration, tail frame appended without disturbing middle frames
// f10 throws, f1..f9 single-line bodies: each call line is the frame line; lambda@call line; tail frame = main@spawn line
// with O2 optimization on, all middle frames inline-collapse, only the creator frame (main@spawn line) survives
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::f10\(\)\(.*TC-CREATOR-014\.cj:33\)
// (not O2) ASSERT: regex at creator::f9\(\)\(.*TC-CREATOR-014\.cj:35\)
// (not O2) ASSERT: regex at creator::f8\(\)\(.*TC-CREATOR-014\.cj:36\)
// (not O2) ASSERT: regex at creator::f7\(\)\(.*TC-CREATOR-014\.cj:37\)
// (not O2) ASSERT: regex at creator::f6\(\)\(.*TC-CREATOR-014\.cj:38\)
// (not O2) ASSERT: regex at creator::f5\(\)\(.*TC-CREATOR-014\.cj:39\)
// (not O2) ASSERT: regex at creator::f4\(\)\(.*TC-CREATOR-014\.cj:40\)
// (not O2) ASSERT: regex at creator::f3\(\)\(.*TC-CREATOR-014\.cj:41\)
// (not O2) ASSERT: regex at creator::f2\(\)\(.*TC-CREATOR-014\.cj:42\)
// (not O2) ASSERT: regex at creator::f1\(\)\(.*TC-CREATOR-014\.cj:43\)
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-014\.cj:47\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-014\.cj:46\)

package creator

func f10(): Unit {
    throw Exception("t11-19")
}
func f9(): Unit { f10() }
func f8(): Unit { f9() }
func f7(): Unit { f8() }
func f6(): Unit { f7() }
func f5(): Unit { f6() }
func f4(): Unit { f5() }
func f3(): Unit { f4() }
func f2(): Unit { f3() }
func f1(): Unit { f2() }

main(): Int64 {
    let fut = spawn {
        f1()
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
