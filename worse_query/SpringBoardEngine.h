//
//  SpringBoardEngine.h
//  worse_query / Gester
//
//  Terminus KRW + RemoteCall bridge for runtime SpringBoard tweaks.
//

#import <Foundation/Foundation.h>
#import "krw.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, SpringBoardPhase) {
    SpringBoardPhaseIdle = 0,
    SpringBoardPhaseKaslr = 1,
    SpringBoardPhaseExploit = 2,
    SpringBoardPhaseFind = 3,
    SpringBoardPhaseRemoteCall = 4,
    SpringBoardPhaseDone = 5,
    SpringBoardPhaseFailed = 6,
    SpringBoardPhaseRemoteCall2 = 7,
    SpringBoardPhaseRemoteCall3 = 8,
};

/// Exact machine/build pair supported by the bundled Terminus profiles.
FOUNDATION_EXPORT NSString *SpringBoardTargetDescription(void);

/// YES when this exact machine/build has a Terminus target profile and a
/// matching RemoteCall route. Unknown targets fail closed.
FOUNDATION_EXPORT BOOL SpringBoardTargetSupported(void);

/// Initializes Terminus and installs the animated Revealer overlay in
/// SpringBoard through RemoteCall. Synchronous; call from a background queue.
/// Returns 0 on success.
FOUNDATION_EXPORT int SpringBoardRunOverlay(
    void (^ _Nullable phase)(SpringBoardPhase), krw_log_block_t _Nullable logger);

/// Initializes Terminus and verifies RemoteCall against SpringBoard with a
/// single remote getpid call. Synchronous; call from a background queue.
/// Returns 0 on success.
FOUNDATION_EXPORT int SpringBoardRunSelfTest(
    void (^ _Nullable phase)(SpringBoardPhase), krw_log_block_t _Nullable logger);

NS_ASSUME_NONNULL_END
