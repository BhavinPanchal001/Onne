//flutter
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonMatchUserWidget extends StatefulWidget {
  final double? percentage;
  final String? otherUserImageUrl;
  final String? otherUserName;
  final double? radius;
  final double? width;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? percentageBackgroundColor;
  final bool? isOnline;
  final bool? isFromCompatibility;
  final bool? isLoading; // New parameter for shimmer effect

  const CommonMatchUserWidget(
      {Key? key,
      required this.otherUserName,
      this.percentageBackgroundColor,
      required this.percentage,
      this.width,
      this.otherUserImageUrl,
      required this.radius,
      this.borderColor,
      this.backgroundColor,
      required this.isOnline,
      required this.isFromCompatibility,
      this.isLoading = false}) // Default to false
      : super(key: key);

  @override
  State<CommonMatchUserWidget> createState() => _CommonMatchUserWidgetState();
}

class _CommonMatchUserWidgetState extends State<CommonMatchUserWidget> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    if (widget.isLoading == true) {
      _shimmerController.repeat();
    }
  }

  @override
  void didUpdateWidget(CommonMatchUserWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading == true && !_shimmerController.isAnimating) {
      _shimmerController.repeat();
    } else if (widget.isLoading == false && _shimmerController.isAnimating) {
      _shimmerController.stop();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Widget _buildShimmerEffect({required Widget child}) {
    if (widget.isLoading != true) return child;

    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Colors.transparent,
                Colors.white54,
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_shimmerAnimation.value),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: child,
    );
  }

  Widget _buildShimmerContainer({
    required double radius,
    Color? color,
    Widget? child,
  }) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.isLoading == true
            ? (Get.find<ColorController>().isDarkMode == true ? Colors.grey[800] : Colors.grey[300])
            : color,
      ),
      child: widget.isLoading == true ? null : child,
    );
  }

  Widget _buildShimmerText({
    required String text,
    required TextStyle style,
    double? width,
  }) {
    if (widget.isLoading == true) {
      return Container(
        width: width ?? 60,
        height: 12,
        decoration: BoxDecoration(
          color: Get.find<ColorController>().isDarkMode == true ? Colors.grey[800] : Colors.grey[300],
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }
    return Text(text, style: style, textAlign: TextAlign.center);
  }

  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.find<ProfileController>();

    return _buildShimmerEffect(
      child: Container(
        padding: EdgeInsets.all(10),
        width: widget.width,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  widget.isLoading == true
                      ? _buildShimmerContainer(radius: widget.radius!)
                      : CircleAvatar(
                          radius: widget.radius,
                          backgroundColor: Colors.transparent,
                          child: (profileController.myUserProfileDetail.profilePictureUrl != null &&
                                  profileController.myUserProfileDetail.profilePictureUrl != "")
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(50),
                                    bottomLeft: Radius.circular(50),
                                    bottomRight: Radius.circular(50),
                                    topRight: Radius.circular(50),
                                  ),
                                  child: CachedNetworkImage(
                                    height: null,
                                    imageUrl: profileController.myUserProfileDetail.profilePictureUrl!,
                                    progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                                    ),
                                    errorWidget: (context, url, error) => const Icon(Icons.error),
                                    imageBuilder: (context, imageProvider) {
                                      return CircleAvatar(
                                        backgroundImage: imageProvider,
                                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                        radius: widget.radius,
                                      );
                                    },
                                  ),
                                )
                              : global.getDefaultUserImage(),
                        ),
                  Container(
                    constraints: BoxConstraints(maxWidth: 70),
                    margin: EdgeInsets.only(top: 12),
                    child: _buildShimmerText(
                      text: global.user!.name ?? "",
                      width: 50,
                      style: TextStyle(
                          color: Get.find<ColorController>().isDarkMode ?? false
                              ? Get.currentRoute.split("/")[1] != "CompatibilityScreen"
                                  ? Colors.white
                                  : theme.secondaryBlueColor
                              : theme.secondaryBlueColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  )
                ],
              ),
              Column(
                children: [
                  Stack(
                    children: [
                      widget.isLoading == true
                          ? _buildShimmerContainer(radius: widget.radius!)
                          : widget.isOnline == true
                              ? Container(
                                  padding: EdgeInsets.all(1.7),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
                                    color: Color(0xFFAEDF6F),
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      color: Colors.white,
                                    ),
                                    child: CircleAvatar(
                                      radius: widget.radius! - 3,
                                      backgroundColor: Colors.transparent,
                                      child: (widget.otherUserImageUrl != null && widget.otherUserImageUrl != "")
                                          ? ClipRRect(
                                              borderRadius: const BorderRadius.only(
                                                topLeft: Radius.circular(50),
                                                bottomLeft: Radius.circular(50),
                                                bottomRight: Radius.circular(50),
                                                topRight: Radius.circular(50),
                                              ),
                                              child: CachedNetworkImage(
                                                height: null,
                                                imageBuilder: (context, imageProvider) {
                                                  return CircleAvatar(
                                                    backgroundImage: imageProvider,
                                                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                                    radius: widget.radius,
                                                  );
                                                },
                                                imageUrl: widget.otherUserImageUrl!,
                                                progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                                  padding: const EdgeInsets.all(8.0),
                                                  child: Center(
                                                      child:
                                                          CircularProgressIndicator(value: downloadProgress.progress)),
                                                ),
                                                errorWidget: (context, url, error) => global.getDefaultUserImage(),
                                              ),
                                            )
                                          : global.getDefaultUserImage(),
                                    ),
                                  ),
                                )
                              : CircleAvatar(
                                  radius: widget.radius,
                                  backgroundColor: Colors.transparent,
                                  child: (widget.otherUserImageUrl != null && widget.otherUserImageUrl != "")
                                      ? ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(50),
                                            bottomLeft: Radius.circular(50),
                                            bottomRight: Radius.circular(50),
                                            topRight: Radius.circular(50),
                                          ),
                                          child: CachedNetworkImage(
                                            height: null,
                                            imageBuilder: (context, imageProvider) {
                                              return CircleAvatar(
                                                backgroundImage: imageProvider,
                                                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                                radius: widget.radius,
                                              );
                                            },
                                            imageUrl: widget.otherUserImageUrl!,
                                            progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Center(
                                                  child: CircularProgressIndicator(value: downloadProgress.progress)),
                                            ),
                                            errorWidget: (context, url, error) => global.getDefaultUserImage(),
                                          ),
                                        )
                                      : global.getDefaultUserImage(),
                                ),
                      // isOnline!
                      //     ? isFromCompatibility == false
                      //         ? Positioned(
                      //             right: 05,
                      //             top: 10,
                      //             child: CircleAvatar(
                      //               radius: 7,
                      //               backgroundColor: Colors.white,
                      //               child: CircleAvatar(
                      //                 backgroundColor: theme.onlineColor,
                      //                 radius: 6,
                      //               ),
                      //             ),
                      //           )
                      //         : Positioned(
                      //             right: 05,
                      //             top: 3,
                      //             child: CircleAvatar(
                      //               radius: 7,
                      //               backgroundColor: Colors.white,
                      //               child: CircleAvatar(
                      //                 backgroundColor: theme.onlineColor,
                      //                 radius: 6,
                      //               ),
                      //             ),
                      //           )
                      //     : SizedBox(),
                    ],
                  ),
                  Container(
                    constraints: BoxConstraints(maxWidth: 70),
                    margin: EdgeInsets.only(top: 12),
                    child: _buildShimmerText(
                      text: widget.otherUserName!,
                      width: 50,
                      style: TextStyle(
                        color: Get.find<ColorController>().isDarkMode ?? false
                            ? Get.currentRoute.split("/")[1] != "CompatibilityScreen"
                                ? Colors.white
                                : theme.secondaryBlueColor
                            : theme.secondaryBlueColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
          Positioned(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: widget.isLoading == true
                  ? _buildShimmerContainer(radius: widget.radius! / 2)
                  : CircleAvatar(
                      radius: widget.radius! / 2,
                      backgroundColor: widget.percentageBackgroundColor ?? Colors.white,
                      child: CircleAvatar(
                        backgroundColor: global.compatibilityColor(widget.percentage!),
                        radius: (widget.radius! / 2) - 3,
                        child: Center(
                          child: Text(
                            "${widget.percentage!.toInt()}%",
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ]),
      ),
    );
  }
}
