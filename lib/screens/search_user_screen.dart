import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/search_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/upgrade_to_premium_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';

// ignore: must_be_immutable
class SearchUserScreen extends StatefulWidget {
  // SearchMatchScreen({super.key, a, o}) : super(a: a, o: o, r: 'SearchMatchScreen');
  final bool isFromChatList;
  const SearchUserScreen({super.key, this.isFromChatList = false});

  @override
  State<SearchUserScreen> createState() => _SearchUserScreenState();
}

class _SearchUserScreenState extends State<SearchUserScreen> {
  ScrollController scrollController = ScrollController();
  SearchUserController searchUserController = Get.find<SearchUserController>();
  BottomNavController bottomNavController = Get.find<BottomNavController>();

  @override
  void initState() {
    super.initState();
    // paginateTask();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(searchUserController.fcSearchUser);
      // Ensure allMatches is loaded with all data
      // Get.find<MatchController>().ensureAllMatchesLoaded();
      // Ensure allChats is loaded when coming from chat list
      if (widget.isFromChatList) {
        Get.find<ChatController>().ensureAllChatsLoaded();
      }
    });
    // searchUserController.getUsers();
  }

  void paginateTask() {
    scrollController.addListener(() async {
      if (global.user!.isPremiumUser!) {
        if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
            !searchUserController.isDataActuallyLoadingForFirstTime &&
            !searchUserController.isAllDataLoaded) {
          searchUserController.isMoreDataAvailable = true;
          searchUserController.isDataActuallyLoadingForFirstTime = true;
          searchUserController.update();
          await searchUserController.getSearchUsers(true);
          searchUserController.isDataActuallyLoadingForFirstTime = false;
          searchUserController.update();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        global.dismissKeyboard(context);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Center(
              child: Stack(
                alignment: Alignment.centerLeft,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Container(
                      child: Text(
                        "SEARCH ONNE USERS",
                        style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    child: GestureDetector(
                      onTap: () async {
                        // Dismiss keyboard using utility function
                        global.dismissKeyboard(context);

                        // Wait a bit for keyboard to dismiss
                        await Future.delayed(Duration(milliseconds: 200));

                        // Then navigate back
                        Get.back();
                      },
                      child: CircleAvatar(
                        backgroundColor: const Color(0xFF242548),
                        // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                        radius: 22,
                        child: Center(
                          child: Image.asset(
                            "assets/images/direction-left 01.png",
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          child: GetBuilder<MatchController>(
            builder: (C) {
              return Padding(
                padding: EdgeInsets.only(
                    bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: CommonTextFormField(
                        focusNode: searchUserController.fcSearchUser,
                        controller: searchUserController.cSearchUser,
                        onChanged: (p0) {
                          EasyDebounce.debounce(
                              'my-debouncer', // <-- An ID for this particular debouncer
                              Duration(milliseconds: 500), // <-- The debounce duration
                              () async {
                            searchUserController.clearDataForLazyLoading();
                            await searchUserController.getSearchUsers(false);
                            if (p0 == "") {
                              searchUserController.fcSearchUser.unfocus();
                            }
                          });
                        },
                        prefixIcon: Container(
                          width: 25,
                          height: 25,
                          child: Center(
                            child: Image.asset(
                              colorController.isDarkMode!
                                  ? "assets/images/searchWhite.png"
                                  : "assets/images/search.png",
                              height: 20,
                            ),
                          ),
                        ),
                        borderRadius: 16,
                        focusBorderColor:
                            colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                        enableBorderColor:
                            colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                        fillColor: colorController.isDarkMode!
                            ? Color(0xFFF6F6F6).withOpacity(0.04)
                            : Color(0xFFF6F6F6).withOpacity(0.4),
                        hintText: "Search here...",
                      ),
                    ),
                    Expanded(
                      child: GetBuilder<SearchUserController>(builder: (c) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 25),
                          child: searchUserController.isUserLoaded
                              ? searchUserController.searchUsers.isNotEmpty
                                  ? RefreshIndicator(
                                      onRefresh: () async {
                                        searchUserController.isUserLoaded = false;
                                        searchUserController.clearDataForLazyLoading();
                                        searchUserController.update();

                                        searchUserController.getSearchUsers(false);
                                      },
                                      child: ListView.builder(
                                          controller: scrollController,
                                          padding: EdgeInsets.zero,
                                          shrinkWrap: true,
                                          itemCount: searchUserController.searchUsers.length,
                                          itemBuilder: (BuildContext context, int index) {
                                            return Column(
                                              children: [
                                                GestureDetector(
                                                  onTap: () async {
                                                    Get.to(() => ProfileScreen(
                                                              isForAnotherUser: true,
                                                              name: searchUserController.searchUsers[index].name,
                                                              userFK: searchUserController.searchUsers[index].numberId!,
                                                            ))!
                                                        .then(
                                                      (value) {
                                                        Get.find<BottomNavController>().currentIndex = 1;
                                                        Get.find<BottomNavController>().update();
                                                        if (value != null && value == "Blocked") {
                                                          searchUserController.isUserLoaded = false;
                                                          searchUserController.clearDataForLazyLoading();
                                                          searchUserController.update();
                                                          searchUserController.getSearchUsers(false);
                                                        }
                                                      },
                                                    );
                                                    // global.showOnlyLoaderDialog(Get.context);
                                                    // await Get.find<ProfileController>().getGeneralProfileDetail(
                                                    //     searchUserController.searchUsers[index].numberId!);
                                                    // global.hideLoader();
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(bottom: 25, top: 0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            CommonCircalAvatar(
                                                              image: searchUserController
                                                                      .searchUsers[index].profilePhotoUrl ??
                                                                  "",
                                                              isOnline:
                                                                  searchUserController.searchUsers[index].isOnline,
                                                            ),
                                                            // CircleAvatar(
                                                            //   backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                                            //   radius: 25,
                                                            //   child: (searchUserController.searchUsers[index].profilePhotoUrl != "" && searchUserController.searchUsers[index].profilePhotoUrl != null)
                                                            //       ? ClipRRect(
                                                            //           borderRadius: BorderRadius.circular(50),
                                                            //           child: CachedNetworkImage(
                                                            //             height: null,
                                                            //             imageUrl: searchUserController.searchUsers[index].profilePhotoUrl!,
                                                            //             progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                                            //               padding: const EdgeInsets.all(8.0),
                                                            //               child: Container(height: 20, width: 20, child: Center(child: CircularProgressIndicator(value: downloadProgress.progress))),
                                                            //             ),
                                                            //             errorWidget: (context, url, error) => const Icon(Icons.error),
                                                            //             imageBuilder: (context, imageProvider) {
                                                            //               return Image.network(searchUserController.searchUsers[index].profilePhotoUrl!);
                                                            //             },
                                                            //           ),
                                                            //         )
                                                            //       : Icon(
                                                            //           Icons.person,
                                                            //           size: 25,
                                                            //           color: Theme.of(context).primaryColor,
                                                            //         ),
                                                            //   // backgroundImage: AssetImage("assets/images/userImage.png"),
                                                            // ),
                                                            Container(
                                                              constraints: BoxConstraints(maxWidth: Get.width - 250),
                                                              // color: Colors.red,
                                                              margin: EdgeInsets.only(left: 15),
                                                              child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    "${searchUserController.searchUsers[index].name}",
                                                                    style: Theme.of(context)
                                                                        .primaryTextTheme
                                                                        .titleMedium!
                                                                        .copyWith(fontWeight: FontWeight.w500),
                                                                  ),
                                                                  global.user!.role == "Admin"
                                                                      ? Text(
                                                                          "${searchUserController.searchUsers[index].email}",
                                                                          style:
                                                                              Theme.of(context).textTheme.displaySmall!,
                                                                        )
                                                                      : SizedBox()
                                                                ],
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                        widget.isFromChatList
                                                            ? GetBuilder<MatchController>(
                                                                builder: (matchController) {
                                                                  bool isAlreadyMatch = matchController.allMatches.any(
                                                                      (user) =>
                                                                          user.matchFk ==
                                                                          searchUserController
                                                                              .searchUsers[index].numberId);

                                                                  return GestureDetector(
                                                                    onTap: () async {
                                                                      // Navigate to chat detail screen
                                                                      global.dismissKeyboard(context);
                                                                      await Future.delayed(Duration(milliseconds: 200));

                                                                      // Check if chat exists using allChats list (no API call needed)
                                                                      final chatController = Get.find<ChatController>();

                                                                      // Ensure allChats is loaded
                                                                      await chatController.ensureAllChatsLoaded();

                                                                      // Find existing chat between users
                                                                      final existingChat =
                                                                          chatController.findChatBetweenUsers(
                                                                              global.user!.userId!,
                                                                              searchUserController
                                                                                  .searchUsers[index].numberId!);

                                                                      if (existingChat != null) {
                                                                        // Chat exists, navigate to it
                                                                        Get.to(() => ChatDetailScreen(
                                                                              userFk: searchUserController
                                                                                  .searchUsers[index].numberId!,
                                                                              userName: searchUserController
                                                                                  .searchUsers[index].name!,
                                                                              userProfile: searchUserController
                                                                                  .searchUsers[index].profilePhotoUrl,
                                                                              chatFk: existingChat.chatId,
                                                                              compatibilityPercentage:
                                                                                  existingChat.compatibilityPercentage,
                                                                              isMatch: existingChat.isMatch,
                                                                            ));
                                                                      } else {
                                                                        // No chat exists, create one first
                                                                        global.showOnlyLoaderDialog(context);
                                                                        await chatController.addChat(
                                                                            searchUserController
                                                                                .searchUsers[index].numberId!);
                                                                        global.hideLoader();

                                                                        if (chatController.singleChatUser.chatId !=
                                                                            null) {
                                                                          Get.to(() => ChatDetailScreen(
                                                                                userFk: searchUserController
                                                                                    .searchUsers[index].numberId!,
                                                                                userName: searchUserController
                                                                                    .searchUsers[index].name!,
                                                                                userProfile: searchUserController
                                                                                    .searchUsers[index].profilePhotoUrl,
                                                                                chatFk: chatController
                                                                                    .singleChatUser.chatId,
                                                                                compatibilityPercentage: chatController
                                                                                    .singleChatUser
                                                                                    .compatibilityPercentage,
                                                                                isMatch: chatController
                                                                                    .singleChatUser.isMatch,
                                                                              ));
                                                                        }
                                                                      }
                                                                    },
                                                                    child: Container(
                                                                      height: 40,
                                                                      width: 40,
                                                                      child: Center(
                                                                        child: Center(
                                                                          child: CommonShaderMaskIcon(
                                                                            hasFocus: true,
                                                                            child: Image.asset(
                                                                              "assets/images/chat.png",
                                                                              height: 19,
                                                                              color: Colors.white,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      decoration: BoxDecoration(
                                                                          shape: BoxShape.circle,
                                                                          color: theme.getCommonGreyBGColor()),
                                                                    ),
                                                                  );
                                                                },
                                                              )
                                                            : GetBuilder<MatchController>(
                                                                builder: (matchController) {
                                                                  bool isAlreadyMatch = matchController.allMatches.any(
                                                                      (user) =>
                                                                          user.matchFk ==
                                                                          searchUserController
                                                                              .searchUsers[index].numberId);

                                                                  return GestureDetector(
                                                                    onTap: () async {
                                                                      if (isAlreadyMatch) {
                                                                        // Just navigate to compatibility if already a match
                                                                        global.dismissKeyboard(context);
                                                                        await Future.delayed(
                                                                            Duration(milliseconds: 200));
                                                                        Get.find<BottomNavController>()
                                                                            .isBottomBgBlack = false;
                                                                        Get.find<BottomNavController>().update();
                                                                        Get.find<MatchController>()
                                                                                .currentCompatibilityUserFk =
                                                                            searchUserController
                                                                                .searchUsers[index].numberId!;

                                                                        Get.to(() => CompatibilityScreen(
                                                                              otherUserFK: searchUserController
                                                                                  .searchUsers[index].numberId!,
                                                                              otherUserProfilePic: searchUserController
                                                                                      .searchUsers[index]
                                                                                      .profilePhotoUrl ??
                                                                                  "",
                                                                              otherUserName: searchUserController
                                                                                  .searchUsers[index].name!,
                                                                            ));
                                                                      } else {
                                                                        // Add match first, then navigate
                                                                        await Get.find<MatchController>().addMatch(
                                                                            searchUserController
                                                                                .searchUsers[index].numberId!,
                                                                            searchUserController
                                                                                .searchUsers[index].name!,
                                                                            isFreshOne: true);
                                                                        if (matchController.canGoToCompatibility) {
                                                                          global.dismissKeyboard(context);
                                                                          await Future.delayed(
                                                                              Duration(milliseconds: 200));
                                                                          Get.find<BottomNavController>()
                                                                              .isBottomBgBlack = false;
                                                                          Get.find<BottomNavController>().update();
                                                                          Get.find<MatchController>()
                                                                                  .currentCompatibilityUserFk =
                                                                              searchUserController
                                                                                  .searchUsers[index].numberId!;

                                                                          Get.to(() => CompatibilityScreen(
                                                                                otherUserFK: searchUserController
                                                                                    .searchUsers[index].numberId!,
                                                                                otherUserProfilePic:
                                                                                    searchUserController
                                                                                            .searchUsers[index]
                                                                                            .profilePhotoUrl ??
                                                                                        "",
                                                                                otherUserName: searchUserController
                                                                                    .searchUsers[index].name!,
                                                                              ));
                                                                        } else {
                                                                          Get.to(() => const UpgradeToPremiumScreen());
                                                                        }
                                                                      }
                                                                    },
                                                                    child: Container(
                                                                      padding: EdgeInsets.only(
                                                                          top: 07, bottom: 07, left: 15, right: 15),
                                                                      child: Center(
                                                                        child: Text(
                                                                          isAlreadyMatch ? "View" : "Add",
                                                                          style:
                                                                              Theme.of(context).textTheme.labelMedium,
                                                                        ),
                                                                      ),
                                                                      decoration: BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(50),
                                                                          color: isAlreadyMatch
                                                                              ? Theme.of(context)
                                                                                  .primaryColor
                                                                                  .withOpacity(0.2)
                                                                              : theme.getCommonGreyBGColor()),
                                                                    ),
                                                                  );
                                                                },
                                                              )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                searchUserController.isMoreDataAvailable == true &&
                                                        !searchUserController.isAllDataLoaded &&
                                                        index + 1 == searchUserController.searchUsers.length
                                                    ? Center(
                                                        child: Container(
                                                          margin: const EdgeInsets.only(bottom: 10),
                                                          height: 20,
                                                          width: 20,
                                                          child: const CircularProgressIndicator(),
                                                        ),
                                                      )
                                                    : const SizedBox(),
                                                // index + 1 == searchUserController.searchUsers.length && global.user!.isPremiumUser == false
                                                //     ? PrimaryButton(
                                                //         height: 40,
                                                //         margine: EdgeInsets.only(bottom: 10, left: global.commonPadding, right: global.commonPadding, top: 10),
                                                //         text: "Unlock Unlimited for \$2.99 / month",
                                                //         voidCallback: () {
                                                //           Get.find<InAppPurchaseController>().requestSubscription();
                                                //         },
                                                //       )
                                                //     : const SizedBox()
                                              ],
                                            );
                                          }),
                                    )
                                  : Center(
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          // color: Colors.white.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(20),
                                          // boxShadow: [
                                          //   BoxShadow(
                                          //     color:
                                          //         Colors.black26.withOpacity(0.2),
                                          //     blurRadius: 8,
                                          //     offset: Offset(0, 4),
                                          //   ),
                                          // ],
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Image.asset(
                                              colorController.isDarkMode!
                                                  ? "assets/images/searchWhite.png"
                                                  : "assets/images/search.png",
                                              height: 85,
                                              color: Get.find<ColorController>().isDarkMode == true
                                                  ? Colors.white70
                                                  : Colors.black54,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              searchUserController.cSearchUser.text.isEmpty
                                                  ? "Start typing to find users."
                                                  : "No user found.",
                                              style: Theme.of(context).primaryTextTheme.titleMedium,
                                              textAlign: TextAlign.center,
                                            ),
                                            if (searchUserController.cSearchUser.text.isEmpty)
                                              Padding(
                                                padding: EdgeInsets.only(top: 8.0),
                                                child: Text(
                                                  "Search by name.",
                                                  style: TextStyle(
                                                      color: Get.find<ColorController>().isDarkMode == true
                                                          ? Colors.white70
                                                          : Colors.black),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    )
                              : Center(
                                  child: CircularProgressIndicator(),
                                ),
                        );
                      }),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: BottomNavScreen(
          currentIndex: bottomNavController.currentIndex,
        ),
      ),
    );
  }
}
