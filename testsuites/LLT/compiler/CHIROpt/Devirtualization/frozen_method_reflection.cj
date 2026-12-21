// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: frozen_reflection_lib.cj.d ../pick_defination.py
// EXEC: cp frozen_reflection_lib.cj.d reflpkg.cj
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %compiler %cmp_opt -O0 --output-type=dylib reflpkg.cj -o reflO0.%dylib_suffix
// RUN-EXEC: %run %output ./reflO0.%dylib_suffix
// EXEC: %compiler %cmp_opt -O1 --output-type=dylib reflpkg.cj -o reflO1.%dylib_suffix
// RUN-EXEC: %run %output ./reflO1.%dylib_suffix
// EXEC: %compiler %cmp_opt -O2 %dumpCHIRDebug --output-type=dylib reflpkg.cj -o reflO2.%dylib_suffix
// RUN-EXEC: %run %output ./reflO2.%dylib_suffix
// EXEC: %compiler %cmp_opt -Os --output-type=dylib reflpkg.cj -o reflOs.%dylib_suffix
// RUN-EXEC: %run %output ./reflOs.%dylib_suffix
// EXEC: %compiler %cmp_opt -Oz --output-type=dylib reflpkg.cj -o reflOz.%dylib_suffix
// RUN-EXEC: %run %output ./reflOz.%dylib_suffix
// EXEC: %compiler %cmp_opt -O2 %disableDevirtualization --output-type=dylib reflpkg.cj -o reflControl.%dylib_suffix
// RUN-EXEC: %run %output ./reflControl.%dylib_suffix
// EXEC: %python pick_defination.py reflO2_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg1CIG_E3getHv" | compare %f
// EXEC: %python pick_defination.py reflO2_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg1CIG_E4echoIG0_HG0_" | compare %f
// EXEC: %python pick_defination.py reflO2_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg1SIG_E3getHv" | compare %f
// EXEC: %python pick_defination.py reflO2_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg1SIG_E4echoIG0_HG0_" | compare %f
// EXEC: %python pick_defination.py reflO2_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg7DefaultIG_E12defaultValueHG_" | compare %f
// ASSERT: scan [generic_instantiated]
// ASSERT: scan [noReflectInfo]
// ASSERT: scan-not [imported]
// ASSERT: scan-not declaredParent:

import std.reflect.*

main(args: Array<String>): Int64 {
    let pkg = PackageInfo.load(args[0])
    // Internal specializations of class, struct and default interface methods are not global functions.
    for (name in ["get", "echo", "defaultValue"]) {
        if (!pkg.getFunctions(name).isEmpty()) {
            println("unexpected global function: ${name}")
            return 1
        }
    }
    // Real global functions and their reflection entry points remain available.
    for (name in ["make", "callGet", "run", "exercise"]) {
        if (pkg.getFunctions(name).size != 1) {
            return 2
        }
    }
    if ((pkg.getFunctions("run")[0].apply([]) as Int64) != Some(5)) {
        return 3
    }
    if ((pkg.getFunctions("exercise")[0].apply([]) as Int64) != Some(35)) {
        return 4
    }
    return 0
}
