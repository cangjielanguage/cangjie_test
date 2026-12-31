// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package demo

@When[use_sub == "true"]
import demo.sub.*

@When[use_sub == "true"]
func result(): Int64 { helper() }

@When[use_sub != "true"]
func result(): Int64 { 0 }

main(): Int64 { result() }
