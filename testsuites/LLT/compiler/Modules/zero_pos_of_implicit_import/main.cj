// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: dep.cj mid.cj user.cj
// EXEC: %compiler dep.cj %compile_lib_opt -o libdep.%middle
// EXEC: %compiler mid.cj %compile_lib_opt -o libmid.%middle
// EXEC: %compiler user.cj %compile_lib_opt -o libuser.%middle
// EXEC: %move dep.cjo dep.cjo.bak
// ERRCHECK: %compiler %cmp_opt %n.cj libuser.%middle libmid.%middle libdep.%middle --import-path . -o %output

import user.E

main() {
    let e = E()
}

/* SCAN
error: can not find package 'dep'
 # note: package 'dep' is required by the imported package 'user'
 # help: check if the .cjo file of the package exists in CANGJIE_PATH or CANGJIE_HOME, or use '--import-path' to specify the .cjo file path
1 error generated, 1 error printed.
*/
