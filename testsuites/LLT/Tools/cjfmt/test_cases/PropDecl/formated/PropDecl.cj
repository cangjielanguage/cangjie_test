// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

interface TestInterfaceProp {
    static prop testProp: Int64 {
        get() {
            return 0
        }
    }
}

struct TestStructProp <: TestInterfaceProp {
    static prop testProp: Int64 {
        // ABC
        get() {
            return 0
        }
        // ABC
    }
}

class TestClassProp <: TestInterfaceProp {
    static prop testProp: Int64 {
        get() {
            return 0
        }
    }

    var _v: Int64 = 0
    public mut prop v: Int64 {
        // Write
        set(val) {
            _v = val
        } // End write
        // Read
        get() {
            _v
        } // End read
    }
}

class Base {
    static prop staticProp: Int64 {
        get() {
            return 0
        }
    }

    open prop overrideProp: Int64 {
        get() {
            return 0
        }
    }
}

open class Derived <: Base {
    static redef prop staticProp: Int64 {
        get() {
            return 0
        }
    }

    open override prop overrideProp: Int64 {
        get() {
            return 0
        }
    }
}

open class Son <: Derived {
    static redef prop staticProp: Int64 {
        get() {
            return 0
        }
    }

    override prop overrideProp: Int64 {
        get() {
            return 0
        }
    }
}
