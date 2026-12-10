// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7,9,6
5,7
empty=0,calls=0
fail=0,calls=1
fail=1,calls=2
fail=2,calls=3
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7,9,6
5,7
empty=0,calls=0
fail=0,calls=1
fail=1,calls=2
fail=2,calls=3
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7,9,6
5,7
empty=0,calls=0
fail=0,calls=1
fail=1,calls=2
fail=2,calls=3
*/

struct Item {
    let value: Int64
    init(value: Int64) { this.value = value }
}

class Counter {
    var value: Int64 = 0
}

func measured<T>(value: T, measure: (T) -> Int64): Int64 {
    try {
        let values = VArray<Int64, $2>({ i => measure(value) + i })
        values[1]
    } catch (e: Exception) {
        throw e
    }
}

main() {
    try {
        let ints = VArray<Int64, $2>({ _ => Int64(7) })
        let items = VArray<Item, $2>({ i => Item(8 + i) })
        println("${ints[1]},${items[1].value},${measured("hello", { text => text.size })}")
    } catch (e: Exception) {
        println("UNEXPECTED_VALUE_EXCEPTION")
    }
    let base: Int64 = 5
    try {
        let values = VArray<Int64, $3>({ i => base + i })
        println("${values[0]},${values[2]}")
    } catch (e: Exception) {
        println("UNEXPECTED_EXCEPTION")
    }
    let calls = Counter()
    try {
        let empty = VArray<Int64, $0>({ i =>
            calls.value++
            if (i >= 0) {
                throw Exception("empty callback must not run")
            }
            i
        })
        println("empty=${empty.size},calls=${calls.value}")
    } catch (e: Exception) {
        println("UNEXPECTED_EMPTY_EXCEPTION")
    }
    for (failAt in 0..3) {
        calls.value = 0
        try {
            let values = VArray<Int64, $3>({ i =>
                calls.value++
                if (i == failAt) {
                    throw Exception("stop")
                }
                i
            })
            println("UNEXPECTED_SUCCESS:${values[0]}")
        } catch (e: Exception) {
            println("fail=${failAt},calls=${calls.value}")
        }
    }
}
