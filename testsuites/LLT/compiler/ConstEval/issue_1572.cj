/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1572: 常量类型判断擦除泛型实参.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full R_GS: const=55 rt=55\nR_GC: const=false rt=false\nR_GE: const=false rt=false\n

struct GenS<T> { let v: T; const init(v: T) { this.v = v } }
class GenC<T> { let v: T; public const init(v: T) { this.v = v } }
enum GenE<T> { | Val(T) }

const func checkGenS(x: Any): Int64 {
    match (x) {
        case _: GenS<String> => 99
        case s: GenS<Int64> => s.v
        case _ => -1
    }
}
const func checkGenC(x: Any): Bool { x is GenC<String> }
const func checkGenE(x: Any): Bool { x is GenE<String> }

const R_GS = checkGenS(GenS<Int64>(55))
const R_GC = checkGenC(GenC<Int64>(55))
const R_GE = checkGenE(GenE<Int64>.Val(55))

main() {
    println("R_GS: const=${R_GS} rt=${checkGenS(GenS<Int64>(55))}")
    println("R_GC: const=${R_GC} rt=${checkGenC(GenC<Int64>(55))}")
    println("R_GE: const=${R_GE} rt=${checkGenE(GenE<Int64>.Val(55))}")
}
