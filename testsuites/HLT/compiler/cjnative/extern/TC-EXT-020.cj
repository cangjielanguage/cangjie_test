/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan pack-existing:size=1
// ASSERT: scan pack-literal:size=2

// TC-EXT-020: a trailing Array<Extern<RT>> parameter accepts variadic
// packing -- an existing array converts as ONE whole-collection handle
// packed into a singleton, while a literal converts element-wise
// Spec: TP 3.3 ("A trailing Array<Extern<RT>> parameter can also use
//   variadic packing: an existing array can be converted as a single
//   Extern<RT> argument and packed into a singleton array"); s_matrix
//   S-029. NOTE: this surface contradicts ARCH 4.1.2's blanket rejection
//   (issues/extern/3 pins the conflict) -- this case pins the CURRENT
//   implementation behavior described by the dev plan.
// Intent: fc(ints) yields a 1-element array (whole-handle packing);
//   fc([1, 2]) yields a 2-element array (element-wise). Failure signal:
//   either shape flips.
var gConvs: Int64 = 0

class VRT <: ForeignRuntime<VRT> {
    public static func memberAccess(e: Extern<VRT>, field: String): Extern<VRT> { Extern<VRT>(0) }
    public static func indexedAccess(e: Extern<VRT>, i: Any): Extern<VRT> { Extern<VRT>(0) }
    public static func memberUpdate(e: Extern<VRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<VRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<VRT>, args: Array<Any>): Extern<VRT> { Extern<VRT>(0) }
    public static func fromExtern<R>(h: Extern<VRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<VRT> {
        gConvs += 1
        Extern<VRT>(v)
    }
}

func fc(x: Array<Extern<VRT>>): Int64 {
    x.size
}

main(): Int64 {
    let ints = [1, 2]
    let n1 = fc(ints)
    println("pack-existing:size=${n1}")
    let n2 = fc([1, 2])
    println("pack-literal:size=${n2}")
    0
}
