// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

var visits = 0
func returnFromLoop(): Int64 {
    for (i in 0..3) {
        try {
            if (i == 1) { return i }
        } finally {
            for (k in 0..2) { visits += 1 }
        }
    }
    return -1
}
func nestedFinally(): Int64 {
    for (_ in 0..2) {
        try {
            try { return 42 } finally {
                for (_ in 0..2) { visits += 1 }
            }
        } finally {
            for (_ in 0..3) { visits += 1 }
        }
    }
    return 0
}
main(): Int64 {
    if (returnFromLoop() != 1 || visits != 4) { return 1 }
    visits = 0
    if (nestedFinally() != 42 || visits != 5) { return 2 }
    return 0
}
