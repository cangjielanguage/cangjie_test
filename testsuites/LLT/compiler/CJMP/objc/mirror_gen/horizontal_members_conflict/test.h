/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

@interface V {
    int x;
}
@end

@protocol CP
@property (class,getter=getClassX) id x;
@end

@protocol CM
+ (void)x;
@end

@protocol IP
@property (getter=getInstanceX) double x;
@end

@protocol IM
- (void)x;
@end

@protocol OCP
@end

@interface OCI
@end

@interface M : V <CP, CM, IP, IM>
@end

@interface MIVP : V <IP, OCP>
@end

@interface MIPCP : OCI <IP, CP>
@end

@interface MCMIP : OCI <CM, IP>
@end

@interface MIMCM : OCI <IM, CM>
@end

@interface MIMCP : OCI <IM, CP>
@end

@interface MCMCP : OCI <CM, CP>
@end

@interface MIMIP : OCI <IM, IP>
@end