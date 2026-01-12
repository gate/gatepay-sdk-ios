# Gate.io PaySDK iOS Integration Guide


[_简体中文_](README.zh-CN.md)

## Overview

GateOpenPaySDK is an iOS SDK that enables cryptocurrency payments within iOS applications. It supports multiple payment methods, including Gate Pay, wallet connections, and QR code payments, and provides end-to-end payment flow management.

## Prerequisites

You must apply for the required ClientId, Scheme, and related credentials from the Gate Developer Center.

> 💡 **Demo Reference**: For a complete integration example, refer to the [GitHub Demo project](https://github.com/gate/gatepay-sdk-ios/tree/main/Example/SampleApp)

## System Requirements

- iOS 13.0 or later
- Swift 5.9 or later
- Xcode 12.0 or later

## Installation

**The URL will be replaced with the actual path after release**

### Option 1: CocoaPods

1. Add to your project's `Podfile`:

```ruby
platform :ios, '13.0'
use_frameworks!

target 'YourApp' do
  pod 'GateOpenPaySDK', :git => 'https://github.com/gate/gatepay-sdk-ios', :tag => '3.0.1'
end
```

Note: It is recommended to specify a version explicitly.

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
    end
  end
end
```

2. Run the installation command:

```bash
pod install
```

### Option 2: Swift Package Manager (SPM)

1. In Xcode, select `File` > `Add Packages...`
2. Enter the repository URL: `https://github.com/gate/gatepay-sdk-ios`
3. Select a version or branch
4. Click `Add Package`

Or add the dependency directly in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/gate/gatepay-sdk-ios", from: "3.0.1")
]
```

### Option 3: Manual Integration

1. Download and extract the SDK package, and drag `GateOpenPaySDK.xcframework` into your project

## Project Configuration

### 1. Configure Info.plist

Add the following configuration to the project's `Info.plist`:

#### 1.1 URL Scheme Configuration

Add a custom URL Scheme for payment callbacks.
You can use `{ClientId}.gtop_md5_16BitLowercase` for escaping.

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>gatepay[Escaped_ClientID]</string>
        </array>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
    </dict>
</array>
```

#### 1.2 Allowlist Configuration

Add the third-party apps that need to be queried (for example, wallets you want to support for payments) URL Schemes:

- **"gatePay"—Required to open the Gate App for payment**;
- **"bitkeep"—Required to open the Bitget deeplink**;
- **"phantom"—Required to open the Phantom deeplink**.

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>metamask</string>
    <string>trust</string>
    <string>uniswap</string>
    <string>gatepay</string>
    <string>bitkeep</string>
    <string>phantom</string>
    <string>okxwallet</string>
</array>
```

#### 1.3 Permission Control

Add the required network permissions in Info.plist.

#### 1.4 Additional Configuration

In Build Settings, add: `OTHER_LDFLAGS = "-ObjC"`
In General, ensure the framework is set to `Embed & Sign`

### 2. Import the SDK

Import the SDK in files where it is required:

```swift
import GateOpenPaySDK
```

## Quick Start

### 1. Initialize the SDK

Register the SDK when the app launches (typically in `AppDelegate`) or before the first use:

```swift
import GateOpenPaySDK

// In AppDelegate's didFinishLaunchingWithOptions
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // Register the SDK
    GatePaySDK.shared.regist(isDebug: true, clientId: "YOUR_CLIENT_ID")
    
    // Set theme and language
    GatePaySDK.shared.setCurrentMode(isDarkMode: false, language: "zh-Hans")
    
    return true
}
```

Parameter Descriptions:
- `isDebug`: Indicates whether Debug mode is enabled. Must be set to `false` in production
- `clientId`: The Client ID provided by Gate.io

### 2. Handle URL Callbacks

When users return from external wallet apps (such as Phantom or Bitget), you must handle the URL callback. Please add the following code in either `AppDelegate` or `SceneDelegate`:

**SceneDelegate Method (iOS 13+, Recommended):**

```swift
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let url = URLContexts.first?.url else { return }
    GatePaySDK.shared.handleOpenURL(url)
}
```

**AppDelegate Method:**

```swift
func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
    return GatePaySDK.shared.handleOpenURL(url)
}
```

> ⚠️ **Important**: URL callback handling is required. If it is not implemented, the SDK will not be able to correctly process the payment status after the user returns from the wallet app.

### 3. Create Payment Order

Before initiating a payment, create a payment order through your backend service:

```swift
// Order parameters
let amount = "9.9"          // Payment amount
let currency = "USDT"       // Currency
let chain = "ETH"           // Blockchain
let payCurrency = "USDT"    // Payment currency

// Call your backend API to create the order
// Here you need to implement your own communication with the backend
createOrder(amount: amount, currency: currency, chain: chain, payCurrency: payCurrency) { prepayId in
    // Get the prepayId and proceed to the next step
    self.generateSignature(prepayId: prepayId)
}
```

### 4. Generate Signature

> 📖 **Server Integration**: For details on how to generate signatures and integrate APIs on the server side, please refer to the [Gate Pay Server Documentation](https://www.gate.com/docs/gatepay/common/en/)

After obtaining the order ID, generate the payment signature via your backend:

```swift
func generateSignature(prepayId: String) {
    // Call your backend API to generate the signature
    // The backend should return:
    // - timestamp
    // - nonce
    // - signature
    
    requestSignature(prepayId: prepayId) { timestamp, nonce, signature in
        self.startPayment(
            prepayId: prepayId,
            timestamp: timestamp,
            nonce: nonce,
            signature: signature
        )
    }
}
```

### 5. Initiate Payment

Once the signature is obtained, initiate the payment via the SDK:

```swift
func startPayment(prepayId: String, timestamp: String, nonce: String, signature: String) {
    // Create payment parameters
    let payParams = GatePaySDKParams(
        apiKey: "YOUR_CLIENT_ID",
        prepayId: prepayId,
        timestamp: timestamp,
        nonce: nonce,
        signature: signature,
        returnUri: "gatepay[Escaped_ClientID]"
    )
    
    // Initiate the payment
    guard let navigationController = self.navigationController else { return }
    
    GatePaySDK.shared.pushGateOpenPay(navigationController, payModel: payParams) { result in
        // Payment result callback
        if result.isSuccess {
            print("Payment Successful: \(result.message)")
            // Handle payment success
        } else {
            print("Payment Failed: \(result.message)")
            // Handle payment failure
        }
    }
}
```

## Theme & Language Configuration

### Set Theme Mode

The SDK supports both light mode and dark mode:

```swift
// Set to dark mode
GatePaySDK.shared.setCurrentMode(isDarkMode: true, language: "zh-Hans")

// Set to light mode
GatePaySDK.shared.setCurrentMode(isDarkMode: false, language: "zh-Hans")
```

### Set Language

The SDK supports Chinese, English, and multiple other languages:

```swift
// Set to Chinese
GatePaySDK.shared.setCurrentMode(isDarkMode: false, language: "zh-Hans")

// Set to English
GatePaySDK.shared.setCurrentMode(isDarkMode: false, language: "en")
```

| Code | Language | Code | Language |
|------|----------|------|----------|
| `zh-Hans` | Simplified Chinese | `ja` | Japanese |
| `tw` | Traditional Chinese | `ko` | Korean |
| `en` | English | `vi` | Vietnamese |
| `in` | Indonesian | `th` | Thai |
| `es` | Spanish | `fr` | French |
| `de` | German | `it` | Italian |
| `pt` | Portuguese (Portugal) | `br` | Portuguese (Brazil) |
| `ru` | Russian | `ar` | Arabic |
| `tr` | Turkish | `uk` | Ukrainian |

### Custom Colors

The SDK supports UI color customization, including text colors, button colors, and more:

```swift
// Define colors for light and dark modes (specific to some text colors like "Gate", "Gate App")
let textColor: GatePayColorTuple = (
    lightColor: .black,
    darkColor: .white
)

let button1Color: [GatePayColorTuple] = [
    (lightColor: .white, darkColor: .black),  // Text color
    (lightColor: .blue, darkColor: .darkGray) // Background color
]

let button2Color: [GatePayColorTuple] = [
    (lightColor: .blue, darkColor: .white),   // Text color
    (lightColor: .white, darkColor: .gray)    // Background color
]

// Apply custom colors
GatePaySDK.shared.setCurrentMode(
    isDarkMode: false,
    language: "zh-Hans",
    textColor: textColor,
    topButtonColor: button1Color,
    botButtonColor: button2Color
)
GatePaySDK.shared.topButtonColor = button1Color
GatePaySDK.shared.botButtonColor = button2Color
```

You can also configure specific colors independently:

```swift
// Set recommended label color
GatePaySDK.shared.recommondColor = (
    lightColor: .systemBlue,
    darkColor: .systemIndigo
)

// Set specific text color
GatePaySDK.shared.textColor = (
    lightColor: .black,
    darkColor: .white
)

// Set progress indicator color
GatePaySDK.shared.iconColor = (
    lightColor: .gray,
    darkColor: .lightGray
)
```

## Wallet Connection

The SDK provides wallet connection capabilities and supports connecting to third-party wallets via the WalletConnect protocol.

### Configure WalletConnect

Before using wallet connection features, you must configure WalletConnect parameters:

```swift
GatePaySDK.shared.setWalletConnect(
    groupId: "group.com.yourapp.shared",
    projectName: "Your app name",
    projectIcon: "https://gate.io/favicon.ico" // Your app icon
)
```

#### Parameter Description

- **groupId** (String, Required)
  - Description: App Group identifier
  - Purpose: Used to share data between the main app and extensions
  - Format: `group.com.yourcompany.yourapp.shared`
  - Example: `"group.com.example.myapp.shared"`
  - Note: You must enable App Groups in Xcode Capabilities and configure the same identifier

- **projectName** (String, Required)
  - Description: Your app name
  - Purpose: Displayed to users during wallet connection
  - Example: `"My Payment App"`

- **projectIcon** (String, Optional)
  - Description: Application icon URL. A default icon is used if not provided
  - Purpose: Used to display the wallet URL
  - Format: URL
  - Example: `"https://gate.io/favicon.ico"`

#### Configuration Example

```swift
import GateOpenPaySDK

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // 1. Register the SDK
        GatePaySDK.shared.regist(isDebug: true, clientId: "YOUR_CLIENT_ID")
        
        // 2. Configure WalletConnect
        GatePaySDK.shared.setWalletConnect(
            groupId: "group.com.example.myapp.shared",    // Your App Group ID
            projectName: "My App",                        // Your app name
            projectIcon: ""                               // Your URL Scheme
        )
        
        // 3. Set theme and language
        GatePaySDK.shared.setCurrentMode(isDarkMode: false, language: "zh-Hans")
        
        return true
    }
}
```

### Notes

1. **App Groups Configuration**:
   - Select your project Target in Xcode
   - Navigate to Signing & Capabilities
   - Add the App Groups capability
   - Configure the same Group ID used in code

2. **URL Scheme Configuration**:
   - Ensure the `nativeUri` parameter matches the URL Scheme defined in Info.plist
   - Use a unique URL Scheme to avoid conflicts with other apps

3. **Initialization Timing**:
   - It is recommended to configure WalletConnect during app launch (`didFinishLaunchingWithOptions`)
   - Ensure that the configuration is completed before invoking wallet connection features

## API Reference

### GatePaySDK

Core SDK singleton class.

#### Properties

- `shared`: Singleton instance of the SDK
- `isDarkMode`: Indicates whether dark mode is currently enabled
- `language`: Current language setting
- `textColor`: Color used for specific text elements
- `recommondColor`: Color used for recommended labels
- `iconColor`: Icon color
- `topButtonColor`: Top button color (text and background)
- `botButtonColor`: Bottom button color (text and background)
- `isWalletConnected`: Indicates whether a wallet is currently connected
- `currentWalletAccount`: Currently connected wallet account
- `orderEndAction`: Callback triggered when the "Done" button is clicked
- `orderDetailAction`: Callback triggered when the "Order Details" button is clicked
- `contactAction`: Callback triggered when the "Contact Support" button is clicked

#### Methods

##### regist(isDebug:clientId:)

Registers the SDK.

```swift
func regist(isDebug: Bool, clientId: String)
```

Parameters:
- `isDebug`: Indicates whether Debug mode is enabled
- `clientId`: Merchant ID

##### setCurrentMode(isDarkMode:language:textColor:topButtonColor:botButtonColor:)

##### pushGateOpenPay(_:payModel:completion:)

Opens the payment checkout page.

```swift
func pushGateOpenPay(
    _ nav: UINavigationController,
    payModel: GatePaySDKParams,
    completion: @escaping GatePayResultBlock
)
```

Parameters:
- `nav`: Navigation controller
- `payModel`: Payment parameters
- `completion`: Callback for receiving the payment result

### GatePaySDKParams

Payment Parameter Model.

```swift
public struct GatePaySDKParams {
    let apiKey: String          // Merchant API Key
    let prepayId: String        // Prepayment order ID
    let orderDetailUrl: String? // Order details URL (optional)
    let orderUrlEnd: String?    // Order completion URL (optional)
    let contactUrl: String?     // Customer support URL (optional)
    let returnUri: String?      // App return URL Scheme (optional)
    let timestamp: String       // Timestamp
    let nonce: String           // Random string
    let signature: String       // Signature
}
```

#### Parameter Details

##### Required Parameters

- **apiKey** (String)
  - Description: Merchant API Key / Client ID provided by Gate.io
  - Purpose: Used for authentication and order association
  - Example: `"mZ96D37oKk-HrWJc"`

- **prepayId** (String)
  - Description: Prepay order ID returned by your backend service after calling the Gate.io API to create the order
  - Purpose: Uniquely identifies the payment order
  - Example: `"35519171252060239"`

- **timestamp** (String)
  - Description: Timestamp (in seconds) used for signature
  - Purpose: Used for signature verification to prevent replay attacks
  - Example: `"1704067200456"`
  - Note: Must match the timestamp used by the backend when generating the signature

- **nonce** (String)
  - Description: Random string
  - Purpose: Used for signature verification to ensure signature uniqueness
  - Example: `"abc123def456"`
  - Note: Must match the nonce used by the backend when generating the signature

- **signature** (String)
  - Description: Signature string generated by the backend
  - Purpose: Verifies request integrity and authenticity
  - Example: `"a1b2c3d4e5f6..."`
  - Note: The signature must be generated on the server side. Do not generate it on the client side.

##### Optional Parameters

- **orderDetailUrl** (String?, Optional)
  - Description: Deep Link URL to the order details page
  - Purpose: Opened when the user clicks "View Order Details" on the payment page
  - Example: `"yourapp://order/detail?orderId=123456"`
  - Default Behavior: If not set and `GateOpenPaySDK.shared.orderDetailAction` is not implemented, clicking "View Order Details" returns the user to the entry page.

- **orderUrlEnd** (String?, Optional)
  - Description: Deep Link URL after the order is completed
  - Purpose: Opened when the user clicks "Done" after the payment is completed
  - Example: `"yourapp://order/complete?orderId=123456"`
  - Default Behavior: If not set and `GateOpenPaySDK.shared.orderEndAction` is not implemented, clicking "Done" returns the user to the entry page.

- **contactUrl** (String?, Optional)
  - Description: Deep Link URL to the customer support page
  - Purpose: Opened when the user clicks "Contact Support" on the payment page
  - Example: `"yourapp://customer/service"` or `"yourapp://support?from=payment"`
  - Default Behavior: If not set and `GateOpenPaySDK.shared.contactAction` is not implemented, clicking "Contact Support" returns the user to the entry page.

- **returnUri** (String?, Optional)
  - Description: URL Scheme used to return to the app after the payment is completed
  - Purpose: Enables redirection back to your app from third-party wallet apps
  - Example: `"gatepay73967e614a9fd5e3"` or `"yourapp://"`
  - Format: Typically `gatepay[Escaped_ClientID]`
  - Note: Must match the CFBundleURLSchemes configured in Info.plist

#### Relationship Between URL Parameters and Action Callbacks

The SDK provides two mechanisms to handle user actions during the payment flow:

1. **URL Parameters**: Pass Deep Link URL when creating `GatePaySDKParams`
2. **Action Callbacks**: Set callback closures in `GateOpenPaySDK.shared`

Priority: URL parameters > Action callbacks > Default behavior (return to entry page)

##### Order Details Handling

```swift
// Option 1: Using URL Parameters
let params = GatePaySDKParams(
    apiKey: "your_api_key",
    prepayId: "order_123",
    timestamp: "1704067200",
    nonce: "abc123",
    signature: "signature_string",
    orderDetailUrl: "yourapp://order/detail?orderId=123"  // Set the order details URL
)

// Option 2: Using Action Callbacks
GatePaySDK.shared.orderDetailAction = {
    // Custom handling logic
    print("User clicked View Order Details")
    // Navigate to order details page
    // navigationController?.pushViewController(orderDetailVC, animated: true)
}

// If neither is set, clicking "View Order Details" will return the user to the entry page.
```

##### Order Completion Handling

```swift
// Option 1: Using URL Parameters
let params = GatePaySDKParams(
    apiKey: "your_api_key",
    prepayId: "order_123",
    timestamp: "1704067200",
    nonce: "abc123",
    signature: "signature_string",
    orderUrlEnd: "yourapp://order/complete?orderId=123"  // Set the order completion URL
)

// Option 2: Using Action Callbacks
GatePaySDK.shared.orderEndAction = {
    // Custom handling logic
    print("User clicked Done")
    // Navigate to order completion page or home page
    // navigationController?.popToRootViewController(animated: true)
}

// If neither is set, clicking "Done" will return the user to the entry page.
```

##### Contact Support Handling

```swift
// Option 1: Using URL Parameters
let params = GatePaySDKParams(
    apiKey: "your_api_key",
    prepayId: "order_123",
    timestamp: "1704067200",
    nonce: "abc123",
    signature: "signature_string",
    contactUrl: "yourapp://customer/service"  // Set customer service URL
)

// Option 2: Using Action Callbacks
GatePaySDK.shared.contactAction = {
    // Custom handling logic
    print("User clicked Contact Support")
    // Open the customer support page or initiate a support call
    // openCustomerService()
}

// If neither is set, clicking "Contact Support" will return the user to the entry page.
```

#### Usage Tips

1. **Recommend Action callbacks**: More flexible and can be updated dynamically at runtime
2. **Use URL parameters for fixed navigation**: Ideal when the destination page is static and predefined
3. **Hybrid usage is supported**: You may set both; URL parameters always take precedence
4. **Clear callbacks when no longer needed**: Prevents unexpected behavior and potential memory leaks

```swift
// Clear Action callbacks
GatePaySDK.shared.orderDetailAction = nil
GatePaySDK.shared.orderEndAction = nil
GatePaySDK.shared.contactAction = nil
```

### GatePayResponseModel

Payment Result Model.

```swift
public struct GatePayResponseModel {
    public let isSuccess: Bool  // Whether the payment was successful
    public let message: String  // Result message
}
```

### GatePayColorTuple

Color Tuple for Light and Dark Modes.

```swift
public typealias GatePayColorTuple = (lightColor: UIColor, darkColor: UIColor)
```

## Notes

1. **URL Scheme**:
   - Ensure `returnUri` matches the URL Scheme configured in Info.plist
   - Recommended format: `gatepay[Escaped_ClientID]`

2. **Network Environment**:
   - Test environment and production environment use different `clientId`
   - Do not configure `NSAppTransportSecurity` exceptions in production

3. **Error Handling**:
   - Always handle failure cases in payment callbacks
   - It is recommended to check network connectivity before initiating a payment

## FAQs

### Q1: How do I obtain a clientId?
A: Apply via the Gate official website or contact the Gate business team to obtain a merchant account, clientId, and related configuration details.

### Q2: What should I do if the payment callback is not triggered?
A: Check the following:
1. URL Scheme is correctly configured in Info.plist
2. `returnUri` matches the configured URL Scheme
3. URL Scheme handling logic is properly implemented

### Q3: What payment methods are supported?
A: The SDK supports multiple payment methods, including wallet connection and QR code payments. Supported methods depend on your merchant configuration.

## More Version Options

GateOpenPaySDK provides three versions to meet different integration requirements:

| Version | Pod Name | Features |
|---------|----------|----------|
| Full (Current Version · Recommended) | GateOpenPaySDK | Full-featured checkout supporting QR code transfers and wallet payments (including WalletConnect, Phantom, and Bitget Wallet) |
| Sample | GateOpenPaySampleSDK | Lightweight checkout with smaller package size; supports QR code transfers only, wallet payments are not supported |
| Lite | GateOpenPayLiteSDK | Supports redirecting users to the Gate App for payment only |

### Lite Version Integration

The Lite version provides Gate App payment only and must be integrated using a manually downloaded XCFramework.

**How to Use**

1. Initiate Payment (Redirect to Gate App)

```swift
import GateOpenPayLiteSDK

GatePaySDK.shared.openGateAppPay(
    isDebug: false, 
    clientId: "YOUR_CLIENT_ID",
    payModel: params
)
```

2. Handle the Returned Scheme URL Manually

```swift
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts {
        let url = context.url
        if url.scheme?.hasPrefix("gatepay") == true {
            // Handle payment callback
        }
    }
}
```

### Sample Version Integration

The Sample version provides a complete payment UI and supports QR code payments, but does not include WalletConnect, Bitget Wallet, or Phantom wallet integrations. It is suitable for most standard payment scenarios.

The Sample version must be integrated using a manually downloaded XCFramework.

**How to Use**

The integration flow for the Sample version is largely the same as the Full version. Please refer to the Basic Payment Flow section above.

```swift
import GateOpenPaySampleSDK

GatePaySDK.shared.regist(
    isDebug: false,
    clientId: "YOUR_CLIENT_ID"
)

GatePaySDK.shared.setCurrentMode(
    isDarkMode: true,
    language: .zhHans
)

let params = GatePaySDKParams(
    apiKey: "YOUR_CLIENT_ID",
    prepayId: "PREPAY_ORDER_ID",
    timestamp: "TIMESTAMP",
    nonce: "NONCE",
    signature: "SIGNATURE",
    orderDetailUrl: "ORDER_DETAIL_URL",
    orderUrlEnd: "PAYMENT_COMPLETE_REDIRECT_URL",
    returnUri: "gatepay[Escaped_ClientID]://callback",
    contactUrl: "CUSTOMER_SUPPORT_URL"
)

GatePaySDK.shared.pushGateOpenPay(navigationController, payModel: params) { result in
    if result.isSuccess {
        print("Payment Successful: \(result.message)")
    } else {
        print("Payment Failed: \(result.message)")
    }
}
```

## Technical Support

If you have any questions, please contact:
- Email: gatepay@gate.me

## Changelog

### v3.0.1
- Introduced a fully redesigned checkout UI
- Added multi-currency, multi-network instant conversion for payments
- Added Phantom wallet integration
- Added Bitget wallet support for Solana (SOL) and Tron (TRX) networks

### v2.0.0
- Wallet connection support
- QR code payment support
- Added theme and language switching
- Added custom color configuration

### v1.0.0
- Initial release
- Basic payment functionality

