import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonCircalAvatar extends StatelessWidget {
  final String? image;
  final double? height;
  final double? width;
  final double? personIconSize;
  final File? file;
  final bool? isOnline;
  CommonCircalAvatar({super.key, this.image, this.height, this.width, this.personIconSize, this.file, this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        isOnline == true
            ? Container(
                padding: EdgeInsets.all(1.7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: Color(0xFFAEDF6F),
                ),
                child: Container(
                  padding: EdgeInsets.all(2),
                  height: height ?? 50,
                  width: width ?? 50,
                  // radius: 25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: (image != "" && image != null)
                      ? ClipOval(
                          // borderRadius: BorderRadius.circular(50),
                          child: CachedNetworkImage(
                            height: null,
                            imageUrl: image!,
                            // imageBuilder: (context, imageProvider) {
                            //   return CircleAvatar(
                            //     backgroundImage: imageProvider,
                            //     radius: 25,
                            //   );
                            // },
                            fit: BoxFit.cover,
                            progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                            ),
                            errorWidget: (context, url, error) => global.getDefaultUserImage(),
                          ),
                        )
                      : file != null
                          ? ClipOval(child: Image.file(file!))
                          : global.getDefaultUserImage(),
                ),
              )
            : Container(
                padding: EdgeInsets.all(2),
                height: height ?? 50,
                width: width ?? 50,
                // radius: 25,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // color: Colors.white,
                ),
                child: (image != "" && image != null)
                    ? ClipOval(
                        // borderRadius: BorderRadius.circular(50),
                        child: CachedNetworkImage(
                          height: null,
                          imageUrl: image!,
                          // imageBuilder: (context, imageProvider) {
                          //   return CircleAvatar(
                          //     backgroundImage: imageProvider,
                          //     radius: 25,
                          //   );
                          // },
                          fit: BoxFit.cover,
                          progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                          ),
                          errorWidget: (context, url, error) => global.getDefaultUserImage(),
                        ),
                      )
                    : file != null
                        ? ClipOval(child: Image.file(file!))
                        : global.getDefaultUserImage(),
              ),
        // isOnline == false
        //     ? Positioned(
        //         right: 3,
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
      ],
    );
  }
}
