# DggStatisticsSDK

> **TL;DR:** A lightweight analytics SDK for iOS with auto-tracking 
> via Objective-C Runtime method swizzling. Features offline event 
> buffering, batched uploads, and zero manual instrumentation for 
> view controller lifecycle events.

## Context

This SDK was developed during a gradual Swift migration at a previous 
company, where the iOS team was transitioning from a predominantly 
Objective-C codebase. Objective-C was deliberately chosen for this 
module because:

1. **Team maintainability** — At the time, the majority of iOS engineers 
   on the team were more familiar with Objective-C; building the 
   analytics layer in OC ensured the entire team could own and extend it
2. **Runtime introspection** — The AOP-based auto-tracking relies heavily 
   on Method Swizzling and `NSObject` category extensions, which are 
   more idiomatic in Objective-C
3. **Interoperability** — The SDK is fully callable from Swift projects, 
   supporting the mixed-language codebases typical of migration periods

## Why This SDK

Commercial analytics SDKs (Mixpanel, Firebase Analytics) are 
feature-rich but opinionated and heavyweight. This SDK was built 
for scenarios requiring:

- **Full control over the event pipeline** — custom server endpoints, 
  schema, and batching policy
- **Minimal footprint** — no external dependencies beyond Apple 
  system frameworks
- **Transparent instrumentation** — auto-tracking via swizzling 
  without requiring SDK-specific base classes

## Key Features

- **Auto-tracking via AOP** — Method Swizzling automatically captures 
  `UIViewController` lifecycle events and page views without manual 
  instrumentation
- **Custom event tracking** — Supports rich property dictionaries and 
  timed events (`trackTimerStart` / `trackTimerEnd`) for duration 
  measurements
- **Offline buffering** — Events persist to local storage 
  (SQLite / CoreData) to prevent data loss during network outages 
  or app crashes
- **Batched uploads** — Configurable `flushBulkSize` batches events 
  for battery and network efficiency
- **Persistent identity** — iOS Keychain integration maintains 
  consistent device identifiers across app reinstalls
- **Crash reporting** — Built-in exception handling for app stability 
  tracking

## Architecture

Modular design with clear separation of concerns:

- **Core** — `DggAnalyticsSDK` (singleton) manages lifecycle and public APIs
- **Persistence** — `DggAnalyticsDataBase` handles disk-based event queuing
- **Networking** — `DggAnalyticsNetWork` manages asynchronous batch uploads
- **Metaprogramming** — `NSObject+DggSwizzler` provides the foundation 
  for automatic event interception

## Installation

### Manual

1. Clone the repository
2. Drag the `DggStatisticsSDK` folder into your Xcode project
3. Link the following frameworks:
   - `Foundation.framework`
   - `UIKit.framework`
   - `Security.framework`
   - `CoreTelephony.framework`

## Usage

### Initialization

Initialize in `AppDelegate`:

```objc
#import "DggAnalyticsSDK.h"

- (BOOL)application:(UIApplication *)application 
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [DggAnalyticsSDK startWithServerURL:@"https://your-server.com/api"];
    [DggAnalyticsSDK sharedInstance].appName = @"MyApp";
    return YES;
}
```

### Event Tracking

```objc
// Simple event
[[DggAnalyticsSDK sharedInstance] track:@"button_click" 
                             properties:@{@"button_id": @"login"}];

// Timed event
[[DggAnalyticsSDK sharedInstance] trackTimerStart:@"video_play"];
// ... later ...
[[DggAnalyticsSDK sharedInstance] trackTimerEnd:@"video_play" 
                                     properties:@{@"video_id": @"123"}];
```

### User Identification

```objc
[[DggAnalyticsSDK sharedInstance] login:@"user_123456"];
```

## Known Limitations

- Single-endpoint only; multi-destination event routing not supported
- Event schema is dictionary-based rather than type-safe
- Manual installation only (no SPM / CocoaPods support at this time)

## License

MIT
