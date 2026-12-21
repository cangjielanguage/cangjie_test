// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %error_count_limit_all %diag_json %f 2>&1 | compare %f

enum E { A }

extend Int8 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Int16 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Int32 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Int64 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend IntNative {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend UInt8 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend UInt16 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend UInt32 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend UInt64 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend UIntNative {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Float16 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Float32 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Float64 {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Bool {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Unit {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Nothing {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend Rune {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend String {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend<T> Range<T> {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

extend E {
    public mut prop value: Int64 {
        get() { 0 }
        set(_) {}
    }
}

// ASSERT: scan-17 "DiagKind": "sema_invalid_mut_modifier_extend_of_struct"
// ASSERT: scan-3 "DiagKind": "sema_immutable_type_illegal_property"
// ASSERT: scan "Errors": 20
