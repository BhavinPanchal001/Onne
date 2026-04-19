import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/photos_model.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

// ignore: must_be_immutable
class ViewPhoto extends StatefulWidget {
  int? indexx;
  Photos? photos;
  bool? showDeleteOption;

  // ViewPhoto({super.key, a, o}) : super(a: a, o: o, r: 'ViewPhoto');
  ViewPhoto({super.key, this.showDeleteOption, this.indexx, this.photos});

  @override
  State<ViewPhoto> createState() => _ViewPhotoState();
}

class _ViewPhotoState extends State<ViewPhoto> {
  APIHelper apiHelper = APIHelper();
  SplashController splashController = Get.put(SplashController());
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  PageController? pageController;

  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: widget.indexx!);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   pageController = PageController(initialPage: widget.indexx!);
    //   setState(() {});
    //   pageController!.onAttach!((ScrollPosition s) {
    //     pageController!.animateToPage(widget.indexx!, duration: Duration(milliseconds: 500), curve: Curves.bounceIn);
    //   } as ScrollPosition);
    //   pageController!.addListener(
    //     () {
    //       if (pageController!.hasClients) {
    //         pageController!.animateToPage(widget.indexx!, duration: Duration(milliseconds: 500), curve: Curves.bounceIn);
    //       }
    //     },
    //   );
    // });
  }

  removePhotoConfirmationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: "Are you sure want to remove this photo?",
          titleText: "Remove from photos",
          primaryButtonText: "Remove",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            await deletePhoto(
                widget.photos!.photos![widget.indexx!].id!.toString());
            global.hideLoader();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
        );
      },
    );
  }

  Future<bool> _showRemovePhotoConfirmationDialog() async {
    try {
      return await showCupertinoDialog<bool>(
            context: context,
            builder: (context) => Theme(
              data: ThemeData(dialogBackgroundColor: Colors.white),
              child: CupertinoAlertDialog(
                title: Text(
                  "Remove from Photos",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5),
                ),
                content: Text(
                  "Are you sure you want to delete this photo?",
                ),
                actions: <Widget>[
                  CupertinoDialogAction(
                    child: Text(
                      'Cancel',
                    ),
                    onPressed: () {
                      // Dismiss the dialog but don't
                      // dismiss the swiped item
                      return Navigator.of(context).pop();
                    },
                  ),
                  CupertinoDialogAction(
                    child: Text(
                      "Yes",
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () async {
                      global.hideLoader();
                      global.showOnlyLoaderDialog(context);
                      deletePhoto(widget.photos!.photos![widget.indexx!].id!
                          .toString());
                    },
                  ),
                ],
              ),
            ),
          ) ??
          false; // In case the user dismisses the dialog by clicking away from it
    } catch (e) {
      print(
          "Exception - openImageDialog.dart - _showRemovePhotoConfirmationDialog():$e");
      return false;
    }
  }

  Future<void> deletePhoto(String photoId) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.deletePhoto(photoId).then((result) async {
            if (result != null) {
              if (result.errorId == 0) {
                // await getPhotos();
                await Get.find<ProfileController>()
                    .getGeneralProfileDetail(global.user!.userId!);
                // photos = global.currentUserProfileData.photos;
                widget.photos =
                    Get.find<ProfileController>().myUserProfileDetail.photos;
                if ((widget.photos?.photos?.length ?? 0) == 1) {
                  widget.indexx = 1;
                }
                if (widget.indexx == 0) {
                  // widget.indexx = widget.indexx! + 1;
                } else {
                  // widget.indexx = widget.indexx! - 1;
                }
                if (widget.indexx! >= (widget.photos?.photos?.length ?? 0)) {
                  widget.indexx = widget.indexx! - 1;
                }
                setState(() {});
                global.hideLoader();
                // hideLoader();
                if (((widget.photos?.photos?.length) ?? 0) == 0) {
                  Get.back();
                }
                global.showSnackBar(
                    Text("Success! Photo has been removed"), true);
              } else {
                if (result.errorMessage != null) {
                  global.showSnackBar(Text(result.errorMessage), false);
                } else {
                  global.showSnackBar(Text("Something went wrong"), false);
                }
              }
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - updateProfilePic():$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // pageController = PageController(initialPage: widget.indexx!);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.black,
        elevation: 0,
        leadingWidth: 150,
        leading: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  }),
            ),
          ],
        ),
        title: Text(
          "${widget.indexx! + 1} of ${widget.photos?.photos?.length ?? 0}",
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'AvenirLTStd',
            color: Colors.white,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          widget.showDeleteOption ?? false
              ? Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IconButton(
                      icon: Icon(
                        Icons.delete,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        // _showRemovePhotoConfirmationDialog();
                        removePhotoConfirmationDialog();
                      }),
                )
              : SizedBox(),
        ],
      ),
      body: PhotoViewGallery.builder(
        pageController: pageController,

        scrollPhysics: const BouncingScrollPhysics(),
        builder: (BuildContext context, int index) {
          return PhotoViewGalleryPageOptions(
            imageProvider: NetworkImage(widget.photos!.photos![index].url!),
            initialScale: PhotoViewComputedScale.contained * 0.8,
            heroAttributes: PhotoViewHeroAttributes(
                tag: widget.photos!.photos![index].url!),
          );
        },
        itemCount: widget.photos?.photos?.length ?? 0,
        loadingBuilder: (context, event) => Center(
          child: Container(
            width: 20.0,
            height: 20.0,
            child: CircularProgressIndicator(
              value: event == null
                  ? 0
                  : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
            ),
          ),
        ),
        backgroundDecoration: BoxDecoration(
          color: Colors.black,
        ),
        // pageController: widget.pageController,
        onPageChanged: (index) {
          widget.indexx = index;
          setState(() {});
        },
      ),
    );
  }
}
