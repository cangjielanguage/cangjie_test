// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: effect_resume_support.pkg.cj %n.old.cj %n.new.cj
// EXEC: %compiler %cmp_opt --experimental effect_resume_support.pkg.cj --output-type=staticlib -o libstdx.effect.a
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --enable-eh --import-path . -L . -lstdx.effect %n.src.cj -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.old.cj
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --enable-eh --import-path . -L . -lstdx.effect %n.src.cj -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.new.cj
