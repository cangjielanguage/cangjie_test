// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local -O0 %dumpCHIRDebug -Woff unused %f -o %output
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default8explicitIG_" | compare %f --assert_flag=ASSERT_LOCAL
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default8inferredIG_" | compare %f --assert_flag=ASSERT_LOCAL
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default6nestedIG_" | compare %f --assert_flag=ASSERT_LOCAL
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default9copyTupleIG_" | compare %f --assert_flag=ASSERT_LOCAL
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default9heapTupleIG_" | compare %f --assert_flag=ASSERT_NO_REGION
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default13copyableTupleIG_" | compare %f --assert_flag=ASSERT_NO_REGION
// EXEC: %python pick_defination.py generic_tuple_region_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default11returnTupleIG_" | compare %f --assert_flag=ASSERT_NO_REGION
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local -O1 -Woff unused %f -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local -O2 -Woff unused %f -o %output
// EXEC: %run %run_opt %output %run_args
// ASSERT_LOCAL: scan-1 StartRegion()
// ASSERT_LOCAL: scan-1 EndRegion()
// ASSERT_NO_REGION: scan-not StartRegion()
// ASSERT_NO_REGION: scan-not EndRegion()

// These composite types are generic-related, not GenericType. Their runtime-sized
// local storage needs a region even when optimizations can remove the unused value.
func explicit<T>(value: T @local?): Int64 {
    let pair: (T, T) @local? = (value, value)
    let _ = pair
    return 1
}

func inferred<T>(value: T @local?): Int64 {
    let pair = (value, value)
    let _ = pair
    return 2
}

func nested<T>(value: T @local?): Int64 {
    let pair: (Int64, (T, T)) @local? = (3, (value, value))
    let _ = pair
    return 3
}

// Copying a parameter exercises Allocate without constructing a Tuple expression.
func copyTuple<T>(value: (T, T) @local?): Int64 {
    var pair: (T, T) @local? = value
    let _ = pair
    return 4
}

// Heap storage and Copyable tuples must not request a local region.
func heapTuple<T>(value: T): Int64 {
    let pair = (value, value)
    let _ = pair
    return 6
}

func copyableTuple<T>(value: T @local?): Int64 where T <: Copyable {
    let pair = (value, value)
    let _ = pair
    return 7
}

// The returned tuple belongs to the caller's region, not a new callee region.
exclave func returnTuple<T>(value: T @local?): (T, T) @local? {
    (value, value)
}

func checkReturnedTuple(): Bool {
    let pair = returnTuple<Int64>(42)
    return pair[0] == 42 && pair[1] == 42
}

main(): Int64 {
    if (explicit<Int64>(42) != 1 || inferred<Int64>(42) != 2 || nested<Int64>(42) != 3) {
        return 1
    }
    if (copyTuple<Int64>((42, 42)) != 4) {
        return 2
    }
    if (heapTuple<Int64>(42) != 6 || copyableTuple<Int64>(42) != 7) {
        return 3
    }
    if (!checkReturnedTuple()) {
        return 4
    }
    return 0
}
