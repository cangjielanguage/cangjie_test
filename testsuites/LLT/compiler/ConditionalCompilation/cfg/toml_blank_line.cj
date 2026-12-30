// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ./toml_blank
// EXEC: %compiler %cmp_opt %n.cj %conditional_compilation_config_opt="./toml_blank" -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f

// cfg.toml contains blank lines made of spaces/tabs only, which should be skipped like empty lines.

@When[feature1 == "enable"]
func fee() {
    println("feature1 enable")
}

@When[feature2 == "enable"]
func foo() {
    println("feature2 enable")
}

main() {
    fee()
    foo()
}

/* SCAN
feature1 enable
feature2 enable
*/
