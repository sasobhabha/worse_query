//
//  MobileGestaltLocator.m
//  worse_query / Gester
//

#import "MobileGestaltLocator.h"
#import <dlfcn.h>
#import <stdint.h>
#import <sys/stat.h>

static NSString * const kMobileGestaltGroup = @"systemgroup.com.apple.mobilegestaltcache";
static NSString * const kMobileGestaltPlist = @"com.apple.MobileGestalt.plist";

typedef void *(*cq_create_fn)(void);
typedef void (*cq_set_class_fn)(void *, uint64_t);
typedef void (*cq_set_ids_fn)(void *, void *);
typedef void (*cq_set_flags_fn)(void *, uint64_t);
typedef void (*cq_set_part_fn)(void *, uint64_t);
typedef void *(*cq_get_single_result_fn)(void *);
typedef void (*cq_free_fn)(void *);
typedef void *(*co_copy_fn)(void *);
typedef void (*co_free_fn)(void *);
typedef const char *(*co_get_path_fn)(void *);
typedef char *(*co_copy_token_fn)(void *);
typedef bool (*co_ext_activate_fn)(void *, bool);

@interface DirectGestaltHandle : NSObject {
@public
    void *_containerObject;
    void (*_objectFree)(void *);
}
@end

@implementation DirectGestaltHandle
- (void)dealloc {
    if (_containerObject && _objectFree) {
        _objectFree(_containerObject);
        _containerObject = NULL;
    }
#if !__has_feature(objc_arc)
    [super dealloc];
#endif
}
@end

@implementation MobileGestaltLocator

+ (NSString *)normalizePath:(NSString *)path {
    if (!path || path.length == 0) return @"";
    NSString *std = path.stringByStandardizingPath;
    if ([std isEqualToString:@"/var"] || [std hasPrefix:@"/var/"]) {
        std = [@"/private" stringByAppendingString:std];
    }
    return std;
}

+ (nullable NSString *)resolveGestaltContainerPath {
    void *mgr = dlopen("/usr/lib/system/libsystem_containermanager.dylib", RTLD_NOW | RTLD_LOCAL);
    if (!mgr) return nil;

    cq_create_fn query_create = (cq_create_fn)dlsym(mgr, "container_query_create");
    cq_set_class_fn query_set_class = (cq_set_class_fn)dlsym(mgr, "container_query_set_class");
    cq_set_ids_fn query_set_group_identifiers = (cq_set_ids_fn)dlsym(mgr, "container_query_set_group_identifiers");
    cq_set_flags_fn query_set_flags = (cq_set_flags_fn)dlsym(mgr, "container_query_operation_set_flags");
    cq_set_part_fn query_set_part = (cq_set_part_fn)dlsym(mgr, "container_query_operation_set_part");
    cq_get_single_result_fn query_get_single_result = (cq_get_single_result_fn)dlsym(mgr, "container_query_get_single_result");
    cq_free_fn query_free = (cq_free_fn)dlsym(mgr, "container_query_free");
    co_copy_fn object_copy = (co_copy_fn)dlsym(mgr, "container_object_copy");
    co_free_fn object_free = (co_free_fn)dlsym(mgr, "container_object_free");
    co_get_path_fn object_path = (co_get_path_fn)dlsym(mgr, "container_object_get_path");

    void *(*xpc_string_create_fn)(const char *) = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "xpc_string_create");
    void (*xpc_release_fn)(void *) = (void (*)(void *))dlsym(RTLD_DEFAULT, "xpc_release");

    if (!query_create || !query_set_class || !query_set_group_identifiers ||
        !query_set_flags || !query_get_single_result || !query_free ||
        !object_copy || !object_free || !object_path || !xpc_string_create_fn) {
        dlclose(mgr);
        return nil;
    }

    void *query = query_create();
    if (!query) {
        dlclose(mgr);
        return nil;
    }

    query_set_class(query, 13); // SystemGroup container
    void *group = xpc_string_create_fn(kMobileGestaltGroup.UTF8String);
    query_set_group_identifiers(query, group);
    if (xpc_release_fn) xpc_release_fn(group);

    query_set_flags(query, 0x8100000000ULL);
    if (query_set_part) query_set_part(query, 3); // Library/Caches

    void *borrowed = query_get_single_result(query);
    void *object = borrowed ? object_copy(borrowed) : NULL;
    query_free(query);

    NSString *containerPath = nil;
    if (object) {
        const char *raw = object_path(object);
        if (raw) {
            containerPath = [self normalizePath:[NSString stringWithUTF8String:raw]];
        }
        object_free(object);
    }
    dlclose(mgr);
    return containerPath;
}

+ (nullable NSString *)resolveGestaltPlistPath {
    NSString *container = [self resolveGestaltContainerPath];
    if (container.length > 0) {
        if ([container hasSuffix:@"/Library/Caches"] || [container hasSuffix:@"Library/Caches"]) {
            return [container stringByAppendingPathComponent:kMobileGestaltPlist];
        } else {
            return [[container stringByAppendingPathComponent:@"Library/Caches"] stringByAppendingPathComponent:kMobileGestaltPlist];
        }
    }

    // Default fallback path layout on iOS 15+
    return @"/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist";
}

+ (nullable id)activateSystemGroupExtension:(NSString **)outPlistPath {
    void *mgr = dlopen("/usr/lib/system/libsystem_containermanager.dylib", RTLD_NOW | RTLD_LOCAL);
    if (!mgr) return nil;

    cq_create_fn query_create = (cq_create_fn)dlsym(mgr, "container_query_create");
    cq_set_class_fn query_set_class = (cq_set_class_fn)dlsym(mgr, "container_query_set_class");
    cq_set_ids_fn query_set_group_identifiers = (cq_set_ids_fn)dlsym(mgr, "container_query_set_group_identifiers");
    cq_set_flags_fn query_set_flags = (cq_set_flags_fn)dlsym(mgr, "container_query_operation_set_flags");
    cq_set_part_fn query_set_part = (cq_set_part_fn)dlsym(mgr, "container_query_operation_set_part");
    cq_get_single_result_fn query_get_single_result = (cq_get_single_result_fn)dlsym(mgr, "container_query_get_single_result");
    cq_free_fn query_free = (cq_free_fn)dlsym(mgr, "container_query_free");
    co_copy_fn object_copy = (co_copy_fn)dlsym(mgr, "container_object_copy");
    co_free_fn object_free = (co_free_fn)dlsym(mgr, "container_object_free");
    co_get_path_fn object_path = (co_get_path_fn)dlsym(mgr, "container_object_get_path");
    co_copy_token_fn copy_token = (co_copy_token_fn)dlsym(mgr, "container_copy_sandbox_token");
    co_ext_activate_fn activate_ext = (co_ext_activate_fn)dlsym(mgr, "container_object_sandbox_extension_activate");

    void *(*xpc_string_create_fn)(const char *) = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "xpc_string_create");
    void (*xpc_release_fn)(void *) = (void (*)(void *))dlsym(RTLD_DEFAULT, "xpc_release");

    if (!query_create || !query_set_class || !query_set_group_identifiers ||
        !query_set_flags || !query_get_single_result || !query_free ||
        !object_copy || !object_free || !object_path || !copy_token || !activate_ext || !xpc_string_create_fn) {
        dlclose(mgr);
        return nil;
    }

    void *query = query_create();
    if (!query) {
        dlclose(mgr);
        return nil;
    }

    query_set_class(query, 13);
    void *group = xpc_string_create_fn(kMobileGestaltGroup.UTF8String);
    query_set_group_identifiers(query, group);
    if (xpc_release_fn) xpc_release_fn(group);
    query_set_flags(query, 0x8100000000ULL);
    if (query_set_part) query_set_part(query, 3);

    void *borrowed = query_get_single_result(query);
    void *object = borrowed ? object_copy(borrowed) : NULL;
    query_free(query);
    if (!object) {
        dlclose(mgr);
        return nil;
    }

    const char *raw = object_path(object);
    if (!raw) {
        object_free(object);
        dlclose(mgr);
        return nil;
    }

    char *token = copy_token(object);
    if (!token) {
        object_free(object);
        dlclose(mgr);
        return nil;
    }
    free(token);

    if (!activate_ext(object, false)) {
        object_free(object);
        dlclose(mgr);
        return nil;
    }

    NSString *resPath = [self normalizePath:[NSString stringWithUTF8String:raw]];
    if (outPlistPath) {
        *outPlistPath = [resPath stringByAppendingPathComponent:kMobileGestaltPlist];
    }

    DirectGestaltHandle *handle = [[DirectGestaltHandle alloc] init];
    handle->_containerObject = object;
    handle->_objectFree = object_free;
    dlclose(mgr);
    return handle;
}

@end
