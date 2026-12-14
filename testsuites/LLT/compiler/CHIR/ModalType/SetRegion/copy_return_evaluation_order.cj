// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %f %dumpCHIRDebug -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %python pick_defination.py copy_return_evaluation_order_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default4tailHv" | compare %f --assert_flag=ASSERT_TAIL
// EXEC: %python pick_defination.py copy_return_evaluation_order_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default8explicitHv" | compare %f --assert_flag=ASSERT_EXPLICIT
// ASSERT_TAIL: scan-begin 4readHWlEv
// ASSERT_TAIL: scan-after EndRegion()
// ASSERT_TAIL: scan-after = Tuple(
// ASSERT_EXPLICIT: scan-begin 4readHWlEv
// ASSERT_EXPLICIT: scan-after EndRegion()
// ASSERT_EXPLICIT: scan-after = Tuple(

class Cell {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    public func read(this @local?): Int64 { value }
}
func tail(): ?Int64 @local! {
    let cell: Cell @local! = Cell(42)
    cell.read()
}
func explicit(): ?Int64 @local! {
    let cell: Cell @local! = Cell(42)
    return cell.read()
}
main(): Int64 {
    let first = tail()
    let second = explicit()
    for (_ in 0..32) { tail() }
    if ((first ?? -1) != 42 || (second ?? -1) != 42) { return 1 }
    0
}
