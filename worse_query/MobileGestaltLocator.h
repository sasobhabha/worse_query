//
//  MobileGestaltLocator.h
//  worse_query / Gester
//
//  Locates the on-device MobileGestalt cache container.
//

#ifndef MobileGestaltLocator_h
#define MobileGestaltLocator_h

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MobileGestaltLocator : NSObject

/// Resolves the absolute directory path of systemgroup.com.apple.mobilegestaltcache
/// using containermanagerd APIs.
+ (nullable NSString *)resolveGestaltContainerPath;

/// Resolves the full path to com.apple.MobileGestalt.plist
+ (nullable NSString *)resolveGestaltPlistPath;

/// Activates direct system container extension if available (fallback)
+ (nullable id)activateSystemGroupExtension:(NSString * _Nullable * _Nullable)outPlistPath;

@end

NS_ASSUME_NONNULL_END

#endif /* MobileGestaltLocator_h */
