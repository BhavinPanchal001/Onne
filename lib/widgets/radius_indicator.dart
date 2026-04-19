// flutter
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;

/// RadiusIndicator widget for progressive radius expansion feature
///
/// This widget displays the current search radius and result count to provide
/// users with clear feedback about their search scope. It conditionally renders
/// based on the radius state and provides proper styling consistent with the app theme.
///
/// Features:
/// - Conditional rendering based on radius state
/// - Current radius and result count display
/// - Consistent app theming with gradient support
/// - Proper positioning and responsive layout
/// - Accessibility support
/// - Dark/light mode support
class RadiusIndicator extends StatelessWidget {
  /// Current search radius in miles (null means default/no radius set)
  final double? currentRadius;

  /// Number of results found with current radius
  final int resultCount;

  /// Whether to show the indicator even when radius is null
  final bool forceShow;

  /// Whether the indicator is in a loading state (e.g., during radius expansion)
  final bool isLoading;

  /// Custom margin for the indicator
  final EdgeInsetsGeometry? margin;

  /// Custom padding for the indicator content
  final EdgeInsetsGeometry? padding;

  /// Custom text style for the main text
  final TextStyle? textStyle;

  /// Custom text style for the secondary text
  final TextStyle? secondaryTextStyle;

  const RadiusIndicator({
    Key? key,
    this.currentRadius,
    required this.resultCount,
    this.forceShow = false,
    this.isLoading = false,
    this.margin,
    this.padding,
    this.textStyle,
    this.secondaryTextStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Don't show if radius is null and not forced to show
    if (currentRadius == null && !forceShow) {
      return const SizedBox.shrink();
    }

    final bool isAtMaxRadius = currentRadius != null && currentRadius! >= 500.0;

    return GetBuilder<ColorController>(
      builder: (colorController) {
        return Container(
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Semantics(
            label: _getAccessibilityLabel(),
            child: Container(
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                // Use different styling for maximum radius
                gradient: isAtMaxRadius
                    ? LinearGradient(
                        colors: [
                          Colors.orange.withOpacity(0.15),
                          Colors.orange.withOpacity(0.08),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : global.getCommonGradient() != null
                        ? LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor.withOpacity(0.1),
                              Theme.of(context).primaryColor.withOpacity(0.05),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                color: isAtMaxRadius
                    ? Colors.orange.withOpacity(0.1)
                    : global.getCommonGradient() == null
                        ? Theme.of(context).primaryColor.withOpacity(0.1)
                        : null,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color:
                      isAtMaxRadius ? Colors.orange.withOpacity(0.3) : Theme.of(context).primaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Location icon with different color for max radius
                  Icon(
                    isAtMaxRadius ? Icons.location_on_rounded : Icons.location_on_rounded,
                    size: 16,
                    color: isAtMaxRadius ? Colors.orange : Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 8),

                  // Main text content
                  Flexible(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: _getRadiusText(),
                            style: textStyle ??
                                TextStyle(
                                  fontSize: 13,
                                  color: isAtMaxRadius
                                      ? Colors.orange
                                      : colorController.isDarkMode == true
                                          ? Colors.white
                                          : Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          TextSpan(
                            text: " • ",
                            style: TextStyle(
                              fontSize: 13,
                              color: isAtMaxRadius
                                  ? Colors.orange.withOpacity(0.6)
                                  : colorController.isDarkMode == true
                                      ? Colors.white.withOpacity(0.6)
                                      : Theme.of(context).primaryColor.withOpacity(0.6),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          TextSpan(
                            text: _getResultText(),
                            style: secondaryTextStyle ??
                                TextStyle(
                                  fontSize: 13,
                                  color: isAtMaxRadius
                                      ? Colors.orange.withOpacity(0.8)
                                      : colorController.isDarkMode == true
                                          ? Colors.white.withOpacity(0.8)
                                          : Theme.of(context).primaryColor.withOpacity(0.8),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Gets the radius text to display
  String _getRadiusText() {
    if (currentRadius == null) {
      return "Default search";
    }

    // Show special message when at maximum radius
    if (currentRadius! >= 500.0) {
      return "Maximum search (${currentRadius!.toInt()} miles)";
    }

    return "Within ${currentRadius!.toInt()} miles";
  }

  /// Gets the result count text to display
  String _getResultText() {
    // Show loading text when expanding radius
    if (isLoading) {
      return "Loading...";
    }

    if (resultCount == 0) {
      return "No results";
    } else if (resultCount == 1) {
      return "1 result";
    } else {
      return "$resultCount results";
    }
  }

  /// Gets the accessibility label for screen readers
  String _getAccessibilityLabel() {
    String radiusText;
    if (currentRadius == null) {
      radiusText = "Default search radius";
    } else if (currentRadius! >= 500.0) {
      radiusText = "Maximum search radius of ${currentRadius!.toInt()} miles";
    } else {
      radiusText = "Searching within ${currentRadius!.toInt()} miles";
    }

    String resultText = resultCount == 0
        ? "No results found"
        : resultCount == 1
            ? "1 result found"
            : "$resultCount results found";

    return "$radiusText, $resultText";
  }
}
