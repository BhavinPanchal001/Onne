//flutter
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonMeetUserWidget extends StatelessWidget {
  final double? percentage;
  final String? imageUrl;
  final double? radius;
  final bool? isFromMeet;
  final bool? isOnline;
  const CommonMeetUserWidget(
      {Key? key,
      required this.isFromMeet,
      required this.percentage,
      this.imageUrl,
      required this.radius,
      required this.isOnline})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, alignment: Alignment.bottomRight, children: [
      (imageUrl != null && imageUrl != "")
          // ? isOnline ?? false
          ? isOnline == true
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
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(50),
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                        topRight: Radius.circular(50),
                      ),
                      child: CachedNetworkImage(
                        height: null,
                        imageUrl: imageUrl!,
                        progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                        ),
                        errorWidget: (context, url, error) => CircleAvatar(
                          backgroundColor: Colors.transparent,
                          radius: radius,
                          child: Center(child: global.getDefaultUserImage()),
                          // child: Icon(Icons.error)
                        ),
                        imageBuilder: (context, imageProvider) {
                          return CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            backgroundImage: imageProvider,
                            radius: radius,
                          );
                        },
                      ),
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(50),
                    bottomLeft: Radius.circular(50),
                    bottomRight: Radius.circular(50),
                    topRight: Radius.circular(50),
                  ),
                  child: CachedNetworkImage(
                    height: null,
                    imageUrl: imageUrl!,
                    progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                    ),
                    errorWidget: (context, url, error) => CircleAvatar(
                      backgroundColor: Colors.transparent,
                      radius: radius,
                      child: Center(child: global.getDefaultUserImage()),
                      // child: Icon(Icons.error)
                    ),
                    imageBuilder: (context, imageProvider) {
                      return CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        backgroundImage: imageProvider,
                        radius: radius,
                      );
                    },
                  ),
                )
          // : isOnline ?? false
          : isOnline == true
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
                      // backgroundColor: Theme.of(context).primaryColor,
                      backgroundColor: Colors.transparent,
                      radius: radius,
                      child: global.getDefaultUserImage(),
                    ),
                  ),
                )
              : CircleAvatar(
                  // backgroundColor: Theme.of(context).primaryColor,
                  backgroundColor: Colors.transparent,
                  radius: radius,
                  child: global.getDefaultUserImage(),
                ),
      isOnline == true
          ? Positioned(
              right: -3,
              bottom: -3,
              child: CircleAvatar(
                radius: radius! / 2,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  backgroundColor: global.compatibilityColor(percentage ?? 0),
                  radius: (radius! / 2) - 2,
                  child: Center(
                    child: Text(
                      "${percentage?.round().toString()}%",
                      style:
                          TextStyle(fontSize: isFromMeet! ? 12 : 9, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ),
            )
          : Positioned(
              right: -10,
              bottom: -10,
              child: CircleAvatar(
                radius: radius! / 2,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  backgroundColor: global.compatibilityColor(percentage ?? 0),
                  radius: (radius! / 2) - 2,
                  child: Center(
                    child: Text(
                      " ${percentage != null ? percentage?.round().toString() : "0"}%",
                      style:
                          TextStyle(fontSize: isFromMeet! ? 12 : 9, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
      // isOnline ?? false
      //     ? Positioned(
      //         right: 5,
      //         top: 0,
      //         child: CircleAvatar(
      //           radius: 5,
      //           backgroundColor: Colors.white,
      //           child: CircleAvatar(
      //             backgroundColor: theme.onlineColor,
      //             radius: 4,
      //           ),
      //         ),
      //       )
      //     : SizedBox(),
    ]);
  }
}
