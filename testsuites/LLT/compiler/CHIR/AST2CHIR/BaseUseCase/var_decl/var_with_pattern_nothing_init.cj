// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for #2261: a Nothing initializer has no tuple or enum fields to extract.
// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O0 -g -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output

enum Single { Wrap(Int64) }
enum Nested { Nest(Single, (Int64, String)) }

func tupleReturn(): Int64 {
    let (a, b): (Int64, Int64) = return 42
    return a + b
}

func enumReturn(): Int64 {
    let Wrap(x): Single = return 42
    return x
}

func nestedReturn(): Int64 {
    let Nest(Wrap(x), (y, _)): Nested = return 43
    return x + y
}

func wildcardReturn(): Int64 {
    let (_, (_, _)): (String, (Int64, Bool)) = return 44
    return 0
}

func mutableTupleReturn(): Int64 {
    var (a, b): (Int64, Int64) = return 45
    a += b
    return a
}

func mutableEnumReturn(): Int64 {
    var Wrap(x): Single = return 46
    x += 1
    return x
}

func tupleThrow(): Int64 {
    let (a, b): (Int64, Int64) = throw Exception("tuple")
    return a + b
}

func enumThrow(): Int64 {
    let Wrap(x): Single = throw Exception("enum")
    return x
}

func stop(): Nothing { throw Exception("Nothing call") }

func tupleNothingCall(): Int64 {
    let (a, (b, _)): (Int64, (String, Bool)) = stop()
    return a + b.size
}

func enumNothingCall(): Int64 {
    var Nest(Wrap(x), (y, _)): Nested = stop()
    x += y
    return x
}

func conditionalTuple(leave: Bool): Int64 {
    let (a, b): (Int64, Int64) = if (leave) { return 47 } else { (4, 5) }
    return a + b
}

func conditionalEnum(leave: Bool): Int64 {
    let Wrap(x): Single = if (leave) { return 48 } else { Wrap(6) }
    return x
}

main(): Int64 {
    if (tupleReturn() != 42 || enumReturn() != 42) { return 1 }
    if (nestedReturn() != 43 || wildcardReturn() != 44) { return 2 }
    if (mutableTupleReturn() != 45 || mutableEnumReturn() != 46) { return 3 }
    if (conditionalTuple(true) != 47 || conditionalTuple(false) != 9) { return 4 }
    if (conditionalEnum(true) != 48 || conditionalEnum(false) != 6) { return 5 }
    var caught = 0
    try { tupleThrow() } catch (_: Exception) { caught += 1 }
    try { enumThrow() } catch (_: Exception) { caught += 1 }
    try { tupleNothingCall() } catch (_: Exception) { caught += 1 }
    try { enumNothingCall() } catch (_: Exception) { caught += 1 }
    if (caught != 4) { return 6 }
    return 0
}
