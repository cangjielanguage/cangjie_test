// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

const func divide(a: Int64, b: Int64): Int64 { a / b }
const func caught(a: Int64, b: Int64): Int64 {
    try { divide(a, b) } catch (_: ArithmeticException) { -1 }
}
const func overflow(a: Int64): Int64 {
    try { a + 1 } catch (_: OverflowException) { 7 }
}
const func finalizer(a: Int64, b: Int64): Int64 {
    try { a / b } catch (_: Exception) { 20 }
    finally { caught(1, 0) }
}
const func rethrow(a: Int64, b: Int64): Int64 {
    try {
        try { a / b } catch (e: ArithmeticException) { throw e }
    } catch (_: Exception) { 42 }
}
const func afterFinally(a: Int64, b: Int64): Int64 {
    try {
        try { a / b } catch (_: ArithmeticException) { -1 }
        finally { divide(a, b) }
    } catch (_: ArithmeticException) { 99 }
}
const func sequential(a: Int64, b: Int64): Int64 {
    let first = try { a / b } catch (_: ArithmeticException) { 10 }
    let second = try { a / b } catch (_: ArithmeticException) { 20 }
    return first + second
}
const func shift(a: Int64, b: Int64): Int64 {
    try { a << b } catch (_: ArithmeticException) { 9 }
}
const func escaped(a: Int64, b: Int64): ?Exception {
    try { let _ = a / b; None } catch (e: Exception) { Some(e) }
}
const DIV_ZERO = caught(1, 0)
const NORMAL = caught(6, 2)
const OVERFLOW = overflow(9223372036854775807)
const FINALLY = finalizer(1, 0)
const NORMAL_FINALLY = finalizer(6, 2)
const RETHROW = rethrow(10, 0)
const FINALLY_THROW = afterFinally(1, 0)
const SEQUENTIAL = sequential(1, 0)
const SHIFT = shift(1, 64)
const ESCAPED = escaped(1, 0)
main(): Int64 {
    match (ESCAPED) {
        case Some(error) => if (error.message.isEmpty()) { return 1 }
        case _ => return 1
    }
    if (FINALLY_THROW != 99 || SEQUENTIAL != 30 || SHIFT != 9) { return 1 }
    if (DIV_ZERO != -1 || NORMAL != 3 || OVERFLOW != 7 || FINALLY != 20 ||
        NORMAL_FINALLY != 3 || RETHROW != 42) { return 1 }
    return 0
}
