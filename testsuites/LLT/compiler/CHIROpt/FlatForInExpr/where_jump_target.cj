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

func breakRange(): Int64 {
    var count = 0
    for (i in 0..2) {
        for (j in 0..2 where break) { count += 10 }
        count += 100
    }
    return count
}
func continueRange(): Int64 {
    var count = 0
    for (i in 0..2) {
        count += 1
        for (j in 0..2 where continue) { count += 10 }
        count += 100
    }
    return count
}
func breakClosed(): Int64 {
    var count = 0
    for (i in 0..2) {
        for (j in 0..=1 where break) { count += 10 }
        count += 100
    }
    return count
}
func continueClosed(): Int64 {
    var count = 0
    for (i in 0..2) {
        count += 1
        for (j in 0..=1 where continue) { count += 10 }
        count += 100
    }
    return count
}
func breakArray(): Int64 {
    var count = 0
    for (i in 0..2) {
        for (j in [0, 1] where break) { count += 10 }
        count += 100
    }
    return count
}
func continueArray(): Int64 {
    var count = 0
    for (i in 0..2) {
        count += 1
        for (j in [0, 1] where continue) { count += 10 }
        count += 100
    }
    return count
}
func breakString(): Int64 {
    var count = 0
    for (i in 0..2) {
        for (j in "ab" where break) { count += 10 }
        count += 100
    }
    return count
}
func continueString(): Int64 {
    var count = 0
    for (i in 0..2) {
        count += 1
        for (j in "ab" where continue) { count += 10 }
        count += 100
    }
    return count
}
func bodyJump(): Int64 {
    var count = 0
    for (i in 0..2) {
        for (j in 0..2 where j >= 0) { break }
        count += 1
    }
    return count
}
func breakFinally(): Int64 {
    var count = 0
    for (i in 0..2) {
        try {
            for (j in 0..2 where break) { count += 10 }
            count += 100
        } finally {
            count += 1
        }
    }
    return count
}
func continueFinally(): Int64 {
    var count = 0
    for (i in 0..2) {
        try {
            for (j in 0..2 where continue) { count += 10 }
            count += 100
        } finally {
            count += 1
        }
    }
    return count
}
func breakNestedFinally(): Int64 {
    var count = 0
    for (i in 0..2) {
        try {
            try {
                for (j in [0, 1] where break) { count += 10 }
                count += 100
            } finally {
                count += 1
            }
        } finally {
            count += 2
        }
    }
    return count
}
func continueNestedFinally(): Int64 {
    var count = 0
    for (i in 0..2) {
        try {
            try {
                for (j in "ab" where continue) { count += 10 }
                count += 100
            } finally {
                count += 1
            }
        } finally {
            count += 2
        }
    }
    return count
}
func breakClosedFinally(): Int64 {
    var count = 0
    for (i in 0..2) {
        try {
            for (j in 0..=1 where break) { count += 10 }
            count += 100
        } finally {
            count += 1
        }
    }
    return count
}
func throwInWhere(): Bool { throw Exception("where") }
func throwFinally(): Int64 {
    var count = 0
    try {
        for (i in 0..2) {
            for (j in 0..2 where throwInWhere()) { count += 10 }
            count += 100
        }
    } catch (e: Exception) {
        count += 1
    } finally {
        count += 2
    }
    return count
}
main(): Int64 {
    if (breakRange() != 0) { return 1 }
    if (continueRange() != 2) { return 1 }
    if (breakClosed() != 0) { return 1 }
    if (continueClosed() != 2) { return 1 }
    if (breakArray() != 0) { return 1 }
    if (continueArray() != 2) { return 1 }
    if (breakString() != 0) { return 1 }
    if (continueString() != 2) { return 1 }
    if (bodyJump() != 2) { return 1 }
    if (breakFinally() != 1) { return 1 }
    if (continueFinally() != 2) { return 1 }
    if (breakNestedFinally() != 3) { return 1 }
    if (continueNestedFinally() != 6) { return 1 }
    if (breakClosedFinally() != 1) { return 1 }
    if (throwFinally() != 3) { return 1 }
    return 0
}
