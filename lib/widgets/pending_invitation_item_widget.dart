import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/models/pending_invitation_model.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/secondary_button.dart';
import 'package:onneai_app/utils/global.dart' as global;

class PendingInvitationItemWidget extends StatelessWidget {
  final PendingInvitation invitation;
  final VoidCallback? onResend;
  final VoidCallback? onDelete;

  const PendingInvitationItemWidget({
    Key? key,
    required this.invitation,
    this.onResend,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ColorController colorController = Get.find<ColorController>();

    return Container(
      margin:
          EdgeInsets.symmetric(horizontal: global.commonPadding, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorController.isDarkMode!
            ? const Color(0xFF444567)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorController.isDarkMode!
              ? Color(0xFF595977)
              : theme.commonGreyColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // User Avatar
          CircleAvatar(
            radius: 30,
            backgroundColor: theme.commonGreyColor,
            backgroundImage: invitation.profilePhotoUrl != null &&
                    invitation.profilePhotoUrl!.isNotEmpty
                ? NetworkImage(invitation.profilePhotoUrl!)
                : null,
            child: invitation.profilePhotoUrl == null ||
                    invitation.profilePhotoUrl!.isEmpty
                ? Icon(
                    Icons.person,
                    size: 30,
                    color: colorController.isDarkMode!
                        ? Colors.white
                        : theme.secondaryBlueColor,
                  )
                : null,
          ),

          SizedBox(width: 16),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invitation.requesteeName ?? 'Unknown User',
                  style: TextStyle(
                    color: colorController.isDarkMode!
                        ? Colors.white
                        : theme.secondaryBlueColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  invitation.requesteeEmail ?? '',
                  style: TextStyle(
                    color: colorController.isDarkMode!
                        ? Colors.white.withOpacity(0.7)
                        : theme.secondaryBlueColor.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  _getStatusText(),
                  style: TextStyle(
                    color: _getStatusColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 16),

          // Action Buttons
          Column(
            children: [
              SizedBox(
                width: 100,
                height: 35,
                child: PrimaryButton(
                  text: "Resend",
                  textSize: 12,
                  voidCallback: onResend,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: 100,
                height: 35,
                child: SecondaryButton(
                  text: "Delete",
                  textSize: 12,
                  textColor: Colors.red,
                  voidCallback: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getStatusText() {
    if (invitation.lastSentDate != null) {
      final daysSince =
          DateTime.now().difference(invitation.lastSentDate!).inDays;
      if (daysSince == 0) {
        return 'Sent today';
      } else if (daysSince == 1) {
        return 'Sent yesterday';
      } else {
        return 'Sent $daysSince days ago';
      }
    }
    return 'Pending';
  }

  Color _getStatusColor() {
    ColorController colorController = Get.find<ColorController>();
    if (invitation.lastSentDate != null) {
      final daysSince =
          DateTime.now().difference(invitation.lastSentDate!).inDays;
      if (daysSince > 7) {
        return Colors.orange;
      }
    }
    return colorController.isDarkMode!
        ? Colors.white.withOpacity(0.6)
        : theme.secondaryBlueColor.withOpacity(0.6);
  }
}
