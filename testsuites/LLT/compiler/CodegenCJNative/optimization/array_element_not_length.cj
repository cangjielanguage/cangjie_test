// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/llvm-project/issues/246:
// cj-simple-opt's ICmpOptimization took any value loaded through an array
// pointer for a non-negative length, so an index read from another array
// (indices[0]) was assumed non-negative and the bounds check of arr[idx] was
// folded to true: with idx == -1 this program printed "NEG_ELEM_NO_THROW: 5",
// the length field of arr, instead of throwing IndexOutOfBoundsException.
// Only a load of an array's length field may be treated as non-negative.
// The index must stay a load from an array and "arr.size - 1" must stay an
// unchecked subtraction (@OverflowWrapping), otherwise the IR shape the pass
// misjudged is not produced. The index is derived from args.size so that it
// is not a compile-time constant; the case runs without arguments, so idx is
// -1 and arr[idx] must throw.
//
// testNegativeElementGuarded covers the same defect with a bound that carries
// nsw. A plain "arr.size - 1" leaves the relation between the two bounds
// unprovable, so that shape is rejected by the bound relation alone; once the
// compiler knows the length is positive, "arr.size - 1" becomes "add nsw" and
// the relation is provable, so only the non-negative check on the index keeps
// the comparison. The side effect between the guard and the inner test keeps
// the inner branch condition a plain icmp instead of a merged select.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f

@OverflowWrapping
func testNegativeElement(indices: Array<Int64>, arr: Array<Int64>): Int64 {
    let idx = indices[0]
    if (idx < arr.size - 1) {
        return arr[idx]
    }
    return -999
}

@OverflowWrapping
func testNegativeElementGuarded(indices: Array<Int64>, arr: Array<Int64>): Int64 {
    let idx = indices[0]
    if (arr.size > 0) {
        println("GUARD")
        if (idx < arr.size - 1) {
            return arr[idx]
        }
    }
    return -999
}

main(args: Array<String>) {
    let n = args.size
    let indices = [n - 1] // [-1] when the program runs without arguments
    let arr = [10, 20, 30, 40, 50]
    try {
        let r = testNegativeElement(indices, arr)
        println("NEG_ELEM_NO_THROW: ${r}")
    } catch (e: IndexOutOfBoundsException) {
        println("NEG_ELEM_CAUGHT_OOB") // ASSERT: scan NEG_ELEM_CAUGHT_OOB
    }
    try {
        let r = testNegativeElementGuarded(indices, arr)
        println("NEG_ELEM_GUARDED_NO_THROW: ${r}")
    } catch (e: IndexOutOfBoundsException) {
        println("NEG_ELEM_GUARDED_CAUGHT_OOB") // ASSERT: scan NEG_ELEM_GUARDED_CAUGHT_OOB
    }
}
