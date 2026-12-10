/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::package_fuzz

import std.env.*
import corp::pkg_tf_0.tf_oracle_main
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_1.com.bs.Enu_669514
import corp::pkg_lib_1.com.bs.Enu_669514_match_test
import corp::app_1.com.bs.data.gfunc_818411
import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_0.com.bs.gfunc_818415
import corp::pkg_lib_0.com.bs.service.gfunc_818418
internal import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::pkg_lib_3.com.bs.core.gfunc_818491

protected func gfunc_818374(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}

func main_logic() {
    let depth: Int64 = 5
    try {
        tf_oracle_main()
    } catch (e: Exception) {
        println("TF_ORACLE_FAIL: ${e.toString()}")
    }
    let obj_0 = Clazz_345441()
    Clazz_345441.create_C3(depth - 1)
    let obj_1 = Clazz_345458()
    obj_1.serialize_i14_0(depth - 1)
    obj_1.compute_i7_0(depth - 1)
    obj_1.calculate_i7_1(depth - 1)
    obj_1.checkState_i7_4(depth - 1)
    if (obj_1.checkState_i7_4(depth - 1) != 3.14f32) {
        println("PROBE_FAIL: Clazz_345458.checkState_i7_4")
    }
    obj_1.update_i7_10(depth - 1)
    obj_1.analyze_i10_1(depth - 1)
    obj_1.initialize_i10_2(depth - 1)
    obj_1.synthesize_i10_3(depth - 1)
    obj_1.setValue_i1_0(depth - 1)
    obj_1.compare_i1_1(depth - 1)
    if (obj_1.compare_i1_1(depth - 1) != 114514) {
        println("PROBE_FAIL: Clazz_345458.compare_i1_1")
    }
    let obj_2 = Clazz_345467(42u16, r'R')
    let bt_Array_0: Array<Int64> = [1, 2, 3]
    bt_Array_0.extm_368349(depth - 1)
    Array<Int64>.extm_368350(depth - 1)
    let bt_Option_1: Option<Int64> = Some(42)
    let bt_Int64_2: Int64 = 42
    Int64.extm_368367(depth - 1)
    bt_Int64_2.extm_368368(depth - 1)
    bt_Array_0.extm_368369(depth - 1)
    bt_Array_0.extm_368371(depth - 1)
    bt_Array_0.extm_368372(depth - 1)
    bt_Option_1.extm_368373(depth - 1)
    bt_Option_1.extm_368375(depth - 1)
    bt_Option_1.extm_368376(depth - 1)
    bt_Option_1.extm_368377(depth - 1)
    let bt_UInt32_3: UInt32 = 42
    bt_UInt32_3.extm_368378(depth - 1)
    bt_UInt32_3.extm_368379(depth - 1)
    bt_UInt32_3.extm_368380(depth - 1)
    let bt_UInt8_4: UInt8 = 42
    UInt8.extm_368381(depth - 1)
    bt_UInt8_4.extm_368384(depth - 1)
    bt_UInt8_4.extm_368385(depth - 1)
    UInt8.extm_368393(depth - 1)
    UInt8.extm_368394(depth - 1)
    UInt8.extm_368396(depth - 1)

    // ==== enum 类型测试 ====
    let enu_Enu_669514 = Enu_669514.Ctor_66819885(false, true)
    Enu_669514_match_test(enu_Enu_669514)
    // ==== enum 类型测试结束 ====

    gfunc_818374(depth - 1)
    gfunc_818411(depth - 1)
    gfunc_818412(depth - 1)
    gfunc_818415(depth - 1)
    gfunc_818418(depth - 1)
    gfunc_818431(depth - 1)
    gfunc_818435(depth - 1)
    gfunc_818476(depth - 1)
    gfunc_818488(depth - 1)
    gfunc_818490(depth - 1)
    gfunc_818491(depth - 1)
}

@C
public func cangjie_main(): Unit {
    var ret = 1
    try {
        main_logic()
    } catch (e: Exception) {
        ret = 1
        println("RUNTIME_FAIL: ${e.toString()}")
        exit(1)
    } finally {
        print("cj_main_return_start${ret}cj_main_return_end")
    }
}

@When[os != "iOS"]
main(): Unit {
    try {
        main_logic()
    } catch (e: Exception) {
        println("RUNTIME_FAIL: ${e.toString()}")
        exit(1)
    }
}
