# Subscription Button System

This system provides a smart subscription button that automatically changes based on the user's subscription status.

## Features

- **For Non-Premium Users**: Shows "Unlock Unlimited for $2.99/month" button
- **For Premium Users**: Shows "View Subscription Details" button
- **Subscription Details Dialog**: Shows current plan details, expiry date, and management options

## Usage

### Using the SubscriptionButton Widget

Replace any existing subscription buttons with the new `SubscriptionButton` widget:

```dart
// Old way
PrimaryButton(
  width: Get.width - 80,
  text: "Unlock Unlimited for \$2.99 / month",
  voidCallback: () {
    if (Get.find<InAppPurchaseController>().isSubscriptionIsActivated) {
      global.showSnackBar(Text("Subscription already active on this account"), true);
    } else {
      Get.find<InAppPurchaseController>().requestSubscription();
    }
  },
)

// New way
SubscriptionButton(
  width: Get.width - 80,
  onUpgradePressed: () {
    Get.find<InAppPurchaseController>().requestSubscription();
  },
)
```

## Parameters

- `width`: Button width (optional, defaults to Get.width - 80)
- `height`: Button height (optional)
- `margin`: Button margin (optional)
- `customText`: Custom text for non-premium users (optional)
- `onUpgradePressed`: Callback when upgrade is pressed (optional)

## Subscription Details Dialog

The dialog shows:
- Subscription status (Premium Active)
- Plan details (Unlimited Monthly)
- Price (\$2.99/month)
- Next billing date
- Auto-renewal status
- "Manage Subscription" button (opens App Store/Play Store)

## Files Updated

- `lib/screens/meet_screen.dart`
- `lib/screens/home_screen.dart` (2 buttons)
- `lib/screens/compatibility_screen.dart`
- `lib/screens/upgrade_to_premium_screen.dart`
- `lib/controllers/inapp_purchase_controller.dart` (added response storage)

### Using the Global Dialog Function

You can also show the subscription details dialog directly from anywhere in your app:

```dart
// Show subscription details dialog
global.showSubscriptionDetailsDialog(context);
```

This is useful when you want to show subscription details from:
- Settings screens
- Profile screens  
- Menu items
- Custom buttons

### Settings Integration

The settings screen now has a "Premium" option that:
- Always navigates to the Premium/Upgrade screen
- The Premium screen shows the appropriate `SubscriptionButton`
- **For Premium Users**: Shows "View Subscription Details" button
- **For Non-Premium Users**: Shows "Unlock Unlimited" button
- Provides consistent user experience regardless of subscription status

## How It Works

1. The `SubscriptionButton` checks `global.user?.isPremiumUser`
2. If premium: Shows "View Subscription Details" button → calls `global.showSubscriptionDetailsDialog(context)`
3. If not premium: Shows "Unlock Unlimited" button
4. Premium users can tap to see subscription details and manage their subscription
5. Non-premium users can tap to start the subscription process

## Global Function

The `showSubscriptionDetailsDialog()` function is available globally in `lib/utils/global.dart`:

```dart
/// Shows the subscription details dialog
void showSubscriptionDetailsDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return const SubscriptionDetailsDialog();
    },
  );
}
```