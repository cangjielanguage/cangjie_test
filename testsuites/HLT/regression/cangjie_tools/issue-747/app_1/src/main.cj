/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::app_1

import corp::app_1.com.bs.service.util.config.Clazz_345438
import corp::app_1.com.bs.service.util.config.gfunc_818410
import corp::app_1.com.bs.data.gfunc_818411
import corp::app_1.com.bs.data.gfunc_818412

func main_logic() {
    let depth: Int64 = 5
    let obj_0 = Clazz_345438(114514, 3.14f32)
    obj_0.execute_i3_0(depth - 1)
    obj_0.resolve_i3_1(depth - 1)
    obj_0.compare_i3_2(depth - 1)
    obj_0.query_i3_3(depth - 1)
    obj_0.analyze_i3_4(depth - 1)
    obj_0.calculate_i3_5(depth - 1)
    obj_0.convert_i3_6(depth - 1)
    obj_0.buildResult_i3_8(depth - 1)
    obj_0.resolve_i3_9(depth - 1)
    obj_0.query_i3_10(depth - 1)
    obj_0.update_i6_0(depth - 1)
    obj_0.getValue_i6_2(depth - 1)
    obj_0.analyze_i6_3(depth - 1)
    obj_0.getValue_i6_4(depth - 1)
    obj_0.serialize_i6_6(depth - 1)
    gfunc_818410(depth - 1)
    gfunc_818411(depth - 1)
    gfunc_818412(depth - 1)
}

@C
public func cangjie_main(): Unit {
    var ret = 1
    try {
        main_logic()
    } catch (e: Exception) {
        ret = 1
        e.printStackTrace()
    } finally {
        print("cj_main_return_start${ret}cj_main_return_end")
    }
}

@When[os != "iOS"]
main(): Unit {
    main_logic()
}
