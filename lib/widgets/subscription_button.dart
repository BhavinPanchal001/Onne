import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/primary_button.dart';

class SubscriptionButton extends StatelessWidget {
  final double? width;
  final double? height;
  final EdgeInsets? margin;
  final String? customText;
  final VoidCallback? onUpgradePressed;

  const SubscriptionButton({
    Key? key,
    this.width,
    this.height,
    this.margin,
    this.customText,
    this.onUpgradePressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InAppPurchaseController>(
      builder: (purchaseController) {
        // Check if user has active subscription
        bool hasActiveSubscription = global.user?.isPremiumUser ?? false;

        if (hasActiveSubscription) {
          // Show "View Details" button for premium users
          return PrimaryButton(
            width: width ?? Get.width - 80,
            height: height,
            margine: margin,
            text: "View Subscription Details",
            voidCallback: () {
              global.showSubscriptionDetailsDialog(context);
            },
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.8),
          );
        } else {
          // Show "Unlock Unlimited" button for non-premium users
          return PrimaryButton(
            width: width ?? Get.width - 80,
            height: height,
            margine: margin,
            text: customText ?? "Unlock Unlimited for \$2.99 / month",
            voidCallback: () {
              if (purchaseController.isSubscriptionIsActivated) {
                global.showSnackBar(
                  Text("Subscription already active on this account"),
                  true,
                );
              } else {
                if (onUpgradePressed != null) {
                  onUpgradePressed!();
                } else {
                  // Default upgrade action
                  purchaseController.requestSubscription();
                }
              }
            },
          );
        }
      },
    );
  }
}
