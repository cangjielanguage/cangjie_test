// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// Extracting Some's payload becomes a Nothing-valued Field after specialization.
// Its synthetic Exit must not require the constructor's remaining fields to be initialized.
struct Initialized<T> {
    let value: Int64

    init(input: Option<T>) {
        if (let Some(element) <- input) {
            let _ = element
        }
        value = 7
    }
}

main(): Int64 {
    let specialized = Initialized<Nothing>(None)
    let ordinary = Initialized<Int64>(Some(1))
    if (specialized.value != 7 || ordinary.value != 7) {
        return 1
    }

    return 0
}
