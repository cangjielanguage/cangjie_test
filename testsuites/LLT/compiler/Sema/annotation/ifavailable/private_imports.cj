// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

import ohos.base.*
private import ohos.device_info.DeviceInfo

// Local declarations allow the desugared calls to resolve even without the required imports.
func canIUse(_: String): Bool { true }

class DeviceInfo {
    public static prop sdkApiVersion: Int64 {
        get() { 19 }
    }
}
