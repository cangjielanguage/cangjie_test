/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Case 1
@interface A
+ (void)p;
- (void)p: (int)a;
@property (class, getter=getSP, setter=setSP:) int p;
@end

@interface AA
- (void)p: (int)a;
+ (void)p;
@property (class, getter=getSP, setter=setSP:) int p;
@end

//Case 2
@interface B
+ (void)p: (int)a;
- (void)p;
@property (class, getter=getSP, setter=setSP:) int p;
@end

@interface BB
- (void)p;
+ (void)p: (int)a;
@property (class, getter=getSP, setter=setSP:) int p;
@end

// Case 3
@interface C
+ (void)p;
- (void)p;
+ (void)p: (int)a;
@property (class, getter=getSP, setter=setSP:) int p;
@end

@interface CC
- (void)p;
+ (void)p;
+ (void)p: (int)a;
@property (class, getter=getSP, setter=setSP:) int p;
@end

// Case 4
@interface D
+ (void)p: (int)a;
+ (void)p;
@property (getter=getIP, setter=setIP:) int p;
@end

@interface DD
+ (void)p;
+ (void)p: (int)a;
@property (getter=getIP, setter=setIP:) int p;
@end

// Case 5
@interface F
+ (void)p: (int)a;
+ (void)p;
@property (class, getter=getSP, setter=setSP:) int p;
@property (getter=getIP, setter=setIP:) int p;
@end

@interface FF
+ (void)p;
+ (void)p: (int)a;
@property (class, getter=getSP, setter=setSP:) int p;
@property (getter=getIP, setter=setIP:) int p;
@end