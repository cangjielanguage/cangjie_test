// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 7
// ASSERT: scan 9

class WriteOnly {
    mut prop value: Int64 {
        get() { let _ = WriteOnly(); 1 }
        set(v) { println(v) }
    }
    init() { this.value = 7 }
}
class ReadOnly {
    mut prop value: Int64 {
        get() { 9 }
        set(v) { let _ = ReadOnly() }
    }
    init() { println(this.value) }
}
main() { let _ = WriteOnly(); let _ = ReadOnly() }
