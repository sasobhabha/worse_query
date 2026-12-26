//
//  MobileGestaltAccess.h
//  Ketamine / Gester
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString * const MobileGestaltAccessErrorDomain;

typedef NS_ENUM(NSInteger, MobileGestaltAccessError) {
    MobileGestaltAccessErrorLibraryLoad = 1,
    MobileGestaltAccessErrorMissingSymbol,
    MobileGestaltAccessErrorQueryFailed,
    MobileGestaltAccessErrorNoResult,
    MobileGestaltAccessErrorNoToken,
    MobileGestaltAccessErrorActivationFailed,
    MobileGestaltAccessErrorUnsupported,
};

@interface MobileGestaltAccess : NSObject

@property (nonatomic, readonly, getter=isActive) BOOL active;
@property (nonatomic, readonly, copy, nullable) NSString *mobileGestaltPath;

- (BOOL)activate:(NSError **)error;
- (void)deactivate;

@end

NS_ASSUME_NONNULL_END
