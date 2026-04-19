// flutter
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;

/// ExpandSearchButton widget for progressive radius expansion feature
///
/// This widget displays a button that allows users to expand their search radius
/// when insufficient results are found. It shows loading states and provides
/// clear information about the next radius that will be applied.
///
/// Features:
/// - Loading state management
/// - Accessibility support
/// - Consistent app theming
/// - Clear radius information display
/// - Proper button states (enabled/disabled)
class ExpandSearchButton extends StatelessWidget {
  /// Current search radius in miles
  final double currentRadius;

  /// Next radius that will be applied when button is tapped
  final double nextRadius;

  /// Callback function when button is tapped
  final VoidCallback? onTap;

  /// Whether the button is in loading state
  final bool isLoading;

  /// Whether the button should be disabled
  final bool isDisabled;

  /// Custom width for the button (defaults to full width)
  final double? width;

  /// Custom margin for the button
  final EdgeInsetsGeometry? margin;

  const ExpandSearchButton({
    Key? key,
    required this.currentRadius,
    required this.nextRadius,
    this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.margin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ColorController>(
      builder: (colorController) {
        return Container(
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Semantics(
            button: true,
            enabled: !isDisabled && !isLoading,
            label: isLoading
                ? "Expanding search radius, please wait"
                : "Expand search radius from ${currentRadius.toInt()} to ${nextRadius.toInt()} miles",
            child: GestureDetector(
              onTap: (isDisabled || isLoading) ? null : onTap,
              child: Container(
                width: width ?? double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: (isDisabled || isLoading)
                      ? (colorController.isDarkMode! ? Colors.grey[700] : Colors.grey[300])
                      : Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(50),
                  gradient: (isDisabled || isLoading) ? null : global.getCommonGradient(),
                ),
                child: Stack(
                  children: [
                    // Main button content
                    Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: isLoading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Expanding search...",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Expand search to ${nextRadius.toInt()} miles",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Find more matches in your area",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    // Disabled overlay
                    if (isDisabled && !isLoading)
                      Container(
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode!
                              ? Colors.black.withOpacity(0.3)
                              : Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
