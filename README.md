# Xulo

iOS push, and the native in-app card that belongs in the app. The package downloads a closed binary. It does not compile the SDK source.

Create an app at [xulo.io](https://xulo.io) and copy its API key. The SDK calls `https://api.xulo.io`. You do not pass a server address.

## Requirements

- Xcode 16 or later
- iOS 15 or later
- A physical iPhone for a real push. The simulator can call the API. It does not receive remote notifications.

## Install

In Xcode, choose File → Add Package Dependencies and enter:

```
https://github.com/XuloAI/xulo-ios-sdk
```

Pin exact version 0.2.1.

Add the products to these targets:

| Product | Target |
| --- | --- |
| `Xulo` | The app |
| `XuloExtension` | Notification Service and Notification Content |

Do not add `Xulo` to either extension.

## App setup

Turn on the Push Notifications capability for the app.

Create one App Group and add it to the app and both extensions. On each of those three targets, set the Info.plist key `XuloAppGroup` to that group id. The notification service extension uses that group to store a confirmed delivery receipt until the app uploads it.

```swift
import Xulo

Xulo.logLevel = .verbose
Xulo.start(appId: "YOUR_APP_ID")
```

`appId` is the App ID from Keys & IDs. It is not a secret and it cannot send. `start` calls `https://api.xulo.io` and the App ID alone picks the app. The old `bundleId:` argument still compiles and is ignored. If the App ID is empty, `start` does not register. If notification permission is already authorized or provisional, `start` registers for a token and does not ask again.

`logLevel` is `.off` unless you set it. `.verbose` prints the trace in Xcode. `.error` prints failures only. A live build leaves it off. The log never includes the device token. The extension reads the same level from the app group after `start`.

## Push

Ask for permission, then pass Apple’s token through. Open capture is automatic through the notification-center delegate proxy. Keep the manual `Xulo.didReceive` call for tap routing. A second report of the same tap is ignored.

```swift
Xulo.requestPushPermission { granted in
}
```

The completion is `true` when the person allows notifications. A grant also registers for the token. The call without a completion still works.

```swift
func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
) {
    Xulo.setDeviceToken(deviceToken)
}

func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
) {
    Xulo.didFailToRegister()
}

func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse
) async {
    Xulo.didReceive(userInfo: response.notification.request.content.userInfo)
}
```

`Xulo.subscriptionId` is this install. It stays the same when the token refreshes and when the person logs out.

To handle a link yourself, set `Xulo.onOpen`. Return `true` when the app opened it.

## Images and the long-press card

Text push works with the app target alone. An image, and the long-press card, need both extensions. If the image download fails, the text still arrives.

Notification Service, principal class is your subclass:

```swift
import XuloExtension

final class NotificationService: XuloNotificationService {}
```

Notification Content, principal class is your subclass:

```swift
import XuloExtension

final class NotificationViewController: XuloNotificationViewController {}
```

On the content extension, set `UNNotificationExtensionCategory` to `xulo`. That is the category the payload uses.

Each extension’s bundle id is the app id plus a suffix. Example: `app.example.ios.NotificationService`.

## People, tags, and purchases

```swift
await Xulo.login(externalId: "USER_ID")
Xulo.setTags(["plan": "pro"])
Xulo.addTag(key: "summary", value: "1")
await Xulo.purchase(amount: 1500, currency: "USD", orderId: "ORDER_ID")
await Xulo.logout()
```

`login` takes the id your app already uses, as text. A blank value does not log the device out. `setTags` replaces the tags this install knows. `addTag` writes one key and keeps the others. `"0"` is a value, not a delete. `logout` keeps the subscription id and the push token, and starts a new anonymous person.

`amount` is in minor units. `1500` with `USD` is $15.00. Sending the same order id again replaces that order. A refund is the same order id with the amount that remains.

## In-app

The SDK asks for a card when the app becomes active. Call a named card yourself:

```swift
Xulo.call("checkout")
```

The card in the panel has to be approved, and its trigger has to match that name. A card with no trigger never matches.

## Version

`Xulo.sdkVersion` is `"0.2.1"`.

## 0.2.1

Patch for 0.2.0. The XuloExtension module interface no longer imports XuloCore. Host apps that added a XuloCore stub so 0.2.0 would compile should remove that stub.

## 0.2.0

A tap is recorded automatically. The notification service extension records a confirmed delivery receipt in the App Group. Add the App Group to the app and NSE targets and set `XuloAppGroup` in both Info.plists. The NSE target links `XuloExtension` and subclasses `XuloNotificationService`. Keep the manual `Xulo.didReceive` call for tap routing. Duplicate reports are ignored.
