# Exotel Chatbot iOS SDK

iOS SDK that opens an EasyChat chatbot inside a native app. It verifies the bot's
access token against the EasyChat server, then shows the bot in a `WKWebView` and
bridges native features (speech-to-text, text-to-speech, session IDs, minimize/close)
to the web widget.

Published as **`Exo-CognoChatbot-iOS`** through **Swift Package Manager** (module
`Exo_CognoChatbot_iOS`). The SPM package starts its own version line at **1.0**
(then 1.1, 1.2, …); new versions ship through SPM only. **8.0.1 is the last CocoaPods
release** (CocoaPods trunk is read-only from December 2026).

## Install

### Swift Package Manager

In Xcode: **File → Add Package Dependencies…**, enter

```
https://github.com/exotel/chatbot-ios-sdk.git
```

choose a version (1.0 or later; the default "Up to Next Major Version" rule picks up 1.1, 1.2, …), and add the **Exo-CognoChatbot-iOS** library to your app target.

Or in a `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/exotel/chatbot-ios-sdk.git", from: "1.0.0"),
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "Exo-CognoChatbot-iOS", package: "chatbot-ios-sdk"),
    ]),
]
```

### Moving from CocoaPods to SPM

Apps on a chatbot pod keep working, but get no new versions. To move:

1. Remove the chatbot pod line from your `Podfile` (`pod 'Exo-CognoChatbot-iOS'`, or the
   custom chatbot pod you were given) and run `pod install`.
2. Add the package as above.
3. Use `import Exo_CognoChatbot_iOS`. Apps that used `Exo-CognoChatbot-iOS` already have
   this import; apps on a custom chatbot pod change only their import line.

All calls and `Constants` settings stay as they are.

## Use

```swift
import Exo_CognoChatbot_iOS

Constants.botUrl = "https://<your-easychat-domain>"
Constants.botId = "<bot id>"
Constants.accessToken = "<bot access token>"

let chatbot = ChatbotSDK()
chatbot.verifyToken(viewController: self) { verified in
    // On success the SDK has already presented the chatbot.
}
```

### Configuration

Set these on `Constants` before calling `verifyToken`:

| Property | Required | Meaning |
|---|---|---|
| `botUrl` | yes | Your EasyChat domain, e.g. `https://<your-easychat-domain>` (no trailing slash) |
| `botId` | yes | Bot ID, from the bot's iOS channel page in the EasyChat console |
| `accessToken` | yes | Bot access token, from the same page |
| `chatbotSelectedLanguage` | no | Language code to open the bot in; default `en` |
| `customParams` | no | Extra query parameters for the bot, e.g. `"user_id=42&city=Dubai"`; values must already be URL-encoded |
| `campaignLinkQueryId` | no | Campaign link query ID, when the bot is opened from a campaign link |
| `hideWelcomeMessageAtStart` | no | `true` hides the welcome message when the bot opens |
| `customerID` | no | Customer ID added to the bot URL as `customerID=…` (the SDK URL-encodes it) |
| `persistSession` | no | `true` keeps the chat and LiveChat session across app launches (LiveChat for up to 30 minutes); default `false` |

`verifyToken` checks the token with the EasyChat server and, on success, presents the
chatbot full screen. After that, `dispWebView(viewController:)` presents it again.

Known limit: the video recorder widget does not work inside the WebView.

### Permissions

Add these to your app's `Info.plist`:

| Key | Needed for |
|---|---|
| `NSMicrophoneUsageDescription` | Voice input |
| `NSSpeechRecognitionUsageDescription` | Voice input |
| `NSCameraUsageDescription` | Bots that accept photo or file uploads |
| `NSPhotoLibraryUsageDescription` | Bots that accept photo or file uploads |

iOS stops the app if the chatbot opens the camera, photo library or microphone without the
matching key.

## Requirements

- iOS 12+
- Xcode 14+ (the package uses swift-tools-version 5.7)
- Swift 5, no third-party dependencies (Foundation, WebKit, AVFoundation, Speech)

## Build and test

```bash
xcodebuild test -scheme Exo-CognoChatbot-iOS \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

or open `Package.swift` in Xcode and run the tests on an iOS simulator.
