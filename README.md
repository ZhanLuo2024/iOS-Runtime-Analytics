# DggStatisticsSDK

A lightweight, high-performance analytics SDK for iOS designed for event tracking and user behavior analysis. Built with Objective-C, it leverages the power of the Objective-C Runtime to provide seamless integration and reliable data collection.

## 🚀 Key Features

*   **AOP-Based Auto-Tracking:** Utilizes **Method Swizzling** (Aspect-Oriented Programming) to automatically capture `UIViewController` life-cycle events and page views without manual instrumentation.
*   **Flexible Event Tracking:** Supports custom event tracking with rich properties, including timing events (`trackTimerStart`, `trackTimerEnd`) for precise duration measurements.
*   **Data Reliability & Persistence:** Features a robust buffering mechanism. Events are cached in a **local database** (SQLite/CoreData) to prevent data loss during network outages or app crashes.
*   **Intelligent Upload Strategy:** Configurable `flushBulkSize` to batch upload events, optimizing for battery life and network efficiency.
*   **Persistent Identity:** Integrates with **iOS Keychain** to maintain consistent device identifiers across app reinstalls.
*   **Exception Handling:** Includes a built-in crash reporting module to track application stability.

## 🛠 Architecture

The SDK is designed with a modular architecture:
*   **Core:** `DggAnalyticsSDK` (Singleton) manages the main lifecycle and public APIs.
*   **Data Persistence:** `DggAnalyticsDataBase` handles disk-based event queuing.
*   **Networking:** `DggAnalyticsNetWork` manages asynchronous batch uploads.
*   **Metaprogramming:** `NSObject+DggSwizzler` provides the foundation for automatic event interception.

## 📦 Installation

### Manual
1. Clone the repository.
2. Drag the `DggStatisticsSDK` folder into your Xcode project.
3. Ensure you link the following frameworks:
    * `Foundation.framework`
    * `UIKit.framework`
    * `Security.framework`
    * `CoreTelephony.framework`

## 💻 Usage

### Initialization
Initialize the SDK in your `AppDelegate`:

```objective-c
#import "DggAnalyticsSDK.h"

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [DggAnalyticsSDK startWithServerURL:@"https://your-analytics-server.com/api"];
    [DggAnalyticsSDK sharedInstance].appName = @"MyAwesomeApp";
    return YES;
}
```

### Event Tracking
```objective-c
// Simple Event
[[DggAnalyticsSDK sharedInstance] track:@"button_click" properties:@{@"button_id": @"login"}];

// Timed Event
[[DggAnalyticsSDK sharedInstance] trackTimerStart:@"video_play"];
// ... later ...
[[DggAnalyticsSDK sharedInstance] trackTimerEnd:@"video_play" properties:@{@"video_id": @"123"}];
```

### User Identification
```objective-c
[[DggAnalyticsSDK sharedInstance] login:@"user_123456"];
```

## ⚖️ License
This project is available under the MIT license.
