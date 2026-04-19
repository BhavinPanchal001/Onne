import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

class SubscriptionDetailsDialog extends StatelessWidget {
  const SubscriptionDetailsDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final InAppPurchaseController purchaseController = Get.find<InAppPurchaseController>();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Subscription Details",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(
                    Icons.close,
                    color: Theme.of(context).iconTheme.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Subscription Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Premium Active",
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                        ),
                        Text(
                          "You have unlimited access to all features",
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Subscription Details
            _buildDetailRow(
              context,
              "Plan",
              "Unlimited Monthly",
              Icons.star,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              "Price",
              "\$2.99/month",
              Icons.attach_money,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              "Next Billing",
              _getNextBillingDate(purchaseController),
              Icons.calendar_today,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              "Auto-Renewal",
              _getAutoRenewalStatus(purchaseController),
              Icons.refresh,
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Column(
              children: [
                PrimaryButton(
                  text: "Manage Subscription",
                  voidCallback: () => _openSubscriptionManagement(),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    "Close",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).iconTheme.color?.withOpacity(0.7),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.black),
              ),
              Text(
                value,
                style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: Colors.black),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getNextBillingDate(InAppPurchaseController controller) {
    try {
      // Try to get expiry date from different sources
      DateTime? expiryDate;

      if (Platform.isIOS) {
        // For iOS, check latest receipt info
        if (controller.inappPurchaseResponse?.latestReceiptInfo != null &&
            controller.inappPurchaseResponse!.latestReceiptInfo!.isNotEmpty) {
          expiryDate = controller.inappPurchaseResponse!.latestReceiptInfo![0].expiryDate;
        }
      } else if (Platform.isAndroid) {
        // For Android, check the purchase response
        if (controller.inAppPurchaseResponse?.expiryDateTime != null) {
          expiryDate = controller.inAppPurchaseResponse!.expiryDateTime;
        }
      }

      if (expiryDate != null) {
        return DateFormat('MMM dd, yyyy').format(expiryDate);
      }

      // If no specific expiry date, show next month as fallback for active subscriptions
      DateTime nextMonth = DateTime.now().add(Duration(days: 30));
      return DateFormat('MMM dd, yyyy').format(nextMonth);
    } catch (e) {
      print("Error getting next billing date: $e");
      // Fallback to next month for active subscriptions
      DateTime nextMonth = DateTime.now().add(Duration(days: 30));
      return DateFormat('MMM dd, yyyy').format(nextMonth);
    }
  }

  String _getAutoRenewalStatus(InAppPurchaseController controller) {
    try {
      if (Platform.isIOS) {
        if (controller.inappPurchaseResponse?.pendingRenewalInfo != null &&
            controller.inappPurchaseResponse!.pendingRenewalInfo!.isNotEmpty) {
          String autoRenewStatus = controller.inappPurchaseResponse!.pendingRenewalInfo![0].autoRenewStatus ?? "0";
          return autoRenewStatus == "1" ? "Enabled" : "Disabled";
        }
      } else if (Platform.isAndroid) {
        if (controller.inAppPurchaseResponse?.autoRenewing != null) {
          return controller.inAppPurchaseResponse!.autoRenewing! ? "Enabled" : "Disabled";
        }
      }

      return "Unknown";
    } catch (e) {
      print("Error getting auto renewal status: $e");
      return "Unknown";
    }
  }

  void _openSubscriptionManagement() async {
    try {
      String url;

      if (Platform.isIOS) {
        // iOS App Store subscription management
        url = "https://apps.apple.com/account/subscriptions";
      } else if (Platform.isAndroid) {
        // Google Play Store subscription management
        url = "https://play.google.com/store/account/subscriptions";
      } else {
        global.showSnackBar(
          Text("Subscription management not available on this platform"),
          false,
        );
        return;
      }

      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        global.showSnackBar(
          Text("Could not open subscription management"),
          false,
        );
      }
    } catch (e) {
      print("Error opening subscription management: $e");
      global.showSnackBar(
        Text("Error opening subscription management"),
        false,
      );
    }
  }
}
