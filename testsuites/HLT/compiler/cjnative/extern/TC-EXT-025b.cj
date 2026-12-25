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
// ASSERT: scan-1 u64:ia;


// TC-EXT-025b: a UInt64-suffixed index beyond the default Int64 range
// passes -- the index type follows the suffix
// Spec: TP 3.5 rejected list ("e[0x8000000000000000u64] passes a UInt64
//   index"); s_matrix S-050 positive side.
// Intent: e[0x8000000000000000u64] compiles and traces one indexedAccess.
//   Failure signal: rejection.
var gTrace: String = ""

class U64RT <: ForeignRuntime<U64RT> {
    public static func memberAccess(e: Extern<U64RT>, field: String): Extern<U64RT> { Extern<U64RT>(0) }
    public static func indexedAccess(e: Extern<U64RT>, i: Any): Extern<U64RT> {
        gTrace += "ia;"
        Extern<U64RT>(0)
    }
    public static func memberUpdate(e: Extern<U64RT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<U64RT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<U64RT>, args: Array<Any>): Extern<U64RT> { Extern<U64RT>(0) }
    public static func fromExtern<R>(h: Extern<U64RT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<U64RT> { Extern<U64RT>(v) }
}

main(): Int64 {
    let e = U64RT.toExtern<Int64>(0)
    gTrace = "u64:"
    let _ = e[0x8000000000000000u64]
    println(gTrace)
    0
}
