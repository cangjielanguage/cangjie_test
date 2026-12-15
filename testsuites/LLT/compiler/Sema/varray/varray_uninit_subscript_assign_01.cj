// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json %f -o %output
// ASSERT: scan-1 "DiagKind": "chir_used_before_initialization"

func f(): Int64 {
    var va: VArray<Int64, $4>
    va[0] = 1
    return 0
}

main() {
    f()
}
