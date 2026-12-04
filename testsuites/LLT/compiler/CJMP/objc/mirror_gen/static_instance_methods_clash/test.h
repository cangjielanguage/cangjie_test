/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

@interface M
- (void)x;
+ (void)x;
- (void)x: (int)y;
+ (void)x: (int)y;
@end

@interface A
- (void)x;
+ (void)x;
@property int xStatic;
@end

@interface B
- (void)x: (int)y;
+ (void)x: (int)y;
@property int xStatic;
@end