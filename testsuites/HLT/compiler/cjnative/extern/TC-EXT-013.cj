/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 can not instantiate 'Generics-T' by interface or abstract class 'Interface-AbstractRT' for it has unimplemented static member

// TC-EXT-013: an EMPTY interface satisfies the ForeignRuntime bound
// structurally but cannot instantiate it -- using it as a runtime type
// reports the single canonical instantiation diagnostic
// Spec: TP 3.2 rejected list; s_matrix S-014 (dev canonical shape:
//   interfaceRuntimeUnimplemented.cj).
// Intent: the five dynamic forms (member read/write, index read/write,
//   call) against a fully abstract interface runtime are rejected with ONE
//   "can not instantiate ... for it has unimplemented static member"
//   diagnostic naming the interface. Failure signal: acceptance, or a
//   missing instantiation diagnostic.

interface AbstractRT <: ForeignRuntime<AbstractRT> {}

func memberRead(e: Extern<AbstractRT>): Extern<AbstractRT> {
    return e.field
}

func memberWrite(e: Extern<AbstractRT>): Unit {
    e.field = 1
    ()
}

func indexRead(e: Extern<AbstractRT>): Extern<AbstractRT> {
    return e[0]
}

func indexWrite(e: Extern<AbstractRT>): Unit {
    e[0] = 1
    ()
}

func callIt(e: Extern<AbstractRT>): Extern<AbstractRT> {
    return e(1)
}

main(): Int64 {
    0
}
