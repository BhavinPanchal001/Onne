import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/message_model.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/models/user_chat.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/utils/signalr_services.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:badges/badges.dart' as badges;

// ignore: must_be_immutable
class ChatDetailScreen extends StatefulWidget {
  int? userFk;
  String? userName;
  double? compatibilityPercentage;
  String? userProfile;
  int? chatFk;
  bool? isMatch = false;
  // ChatDetailScreen({super.key, a, o}) : super(a: a, o: o, r: 'ChatDetailScreen');
  ChatDetailScreen({
    super.key,
    this.userFk,
    this.isMatch,
    this.userName,
    this.userProfile,
    this.chatFk,
    this.compatibilityPercentage,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final SignalRService _signalRService = SignalRService();
  bool showSendButton = true;
  ProfileController profileController = Get.find<ProfileController>();

  // IO.Socket? socket;
  void connectToServerForSocket() {
    // try {
    //   socket = IO.io("https://onnichatController.chatserverstage.azurewebsites.net/chatHub/", <String, dynamic>{
    //     'transports': ['websocket'],
    //     'autoConnect': false,
    //   });
    //   socket!.connect();
    //   socket!.onConnect((_) {
    //     print('socket connected');
    //   });
    //   socket!.emit("ChatHub", {"data": "data value"});
    //   socket!.on("ChatHub", (data) async {
    //     print("Got event from ChatHub");
    //   });
    //   socket!.onConnectError((data) {
    //     print('Connect Error: $data');
    //   });
    //   socket!.onDisconnect((_) {
    //     print('socket disconnected');
    //   });
    // } catch (e) {
    //   print("Error in chat_detail_screen - connectToServer()");
    // }
  }
  deleteChatConfirmationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure want to remove this chat?''',
          titleText: "Remove Chat",
          primaryButtonText: "Remove",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            await chatController.deleteChat(widget.chatFk!);
            global.hideLoader();
            Get.back(result: "Deleted");
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  // Check if the other user in this chat is blocked
  Future<void> _checkIfUserIsBlocked() async {
    try {
      // Get the other user's ID from the chat
      int otherUserId = widget.userFk ?? 0;
      if (otherUserId == 0) return;
      
      // Check if this user is in the blocked users list
      // You'll need to implement this method in your API helper or global
      bool isUserBlocked = await global.isUserBlocked(otherUserId);
      
      if (isUserBlocked) {
        // Navigate away from this chat screen
        Get.offAll(() => const MainBottomScreen());
        global.showSnackBar(
          Text("This user has been blocked. Chat is no longer accessible."), 
          false
        );
      }
    } catch (e) {
      print("Exception - chat_detail_screen.dart - _checkIfUserIsBlocked(): $e");
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    // socket!.off("ChatHub");
    // socket!.disconnect();
    // _signalRService.stopConnection();
    stopShortPolling();
  }

  void _sendMessage() {
    if (chatController.cMessage.text.isNotEmpty) {
      _signalRService.sendMessage("User", chatController.cMessage.text);
      setState(() {
        // _messages.add(_controller.text);
        // _controller.clear();
        // chatController.cMessage.clear();
      });
    }
  }

  ColorController colorController = Get.find<ColorController>();
  ChatController chatController = Get.put(ChatController());

  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  ScrollController _scrollController = ScrollController();
  // List<Widget> messageList = [];
  Timer? _timer;
  void startShortPolling() {
    const duration = Duration(seconds: 2); // Poll every 5 seconds
    _timer = Timer.periodic(duration, (Timer timer) async {
      print("startShortPolling called");
      try {
        // messageList.clear();
        // chatController.chats.clear();
        // await chatController.getMessages(widget.chatFk!, false);
        await chatController.getRecursiveMessages(widget.chatFk!, false);
        // if()
        // {

        // }
        // chatController.chats.map((e) => e.isNewlyArrived = false).toList();
        chatController.update();
      } catch (e) {
        // Handle error (network issues, etc.)
        print('Error: $e');
      }
    });
  }

  void stopShortPolling() {
    _timer?.cancel();
  }

  void paginateTask() {
    _scrollController.addListener(() async {
      // if (global.user!.isPremiumUser!) {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent &&
          !chatController.isDataActuallyLoadingForFirstTimeForMessages &&
          !chatController.isAllDataLoadedForMessage) {
        chatController.isMoreDataAvailableForMessage = true;
        chatController.isDataActuallyLoadingForFirstTimeForMessages = true;
        chatController.update();
        chatController.pageNumber++;
        await chatController.getMessages(widget.chatFk!, false);
        chatController.isMoreDataAvailableForMessage = false;
        chatController.update();
        chatController.isDataActuallyLoadingForFirstTimeForMessages = false;
        // chatController.chats.map((e) => e.isNewlyArrived = false).toList();
        chatController.update();
        // await matchController.getMatches(true);
        // matchController.update();
      }
      // }
    });
  }

  @override
  void initState() {
    super.initState();
    // connectToServerForSocket();
    // _signalRService.startConnection();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Check if the other user in this chat is blocked
      await _checkIfUserIsBlocked();
      
      paginateTask();
      chatController.cMessage.text = "";
      chatController.chats.clear();
      chatController.pageNumber = 1;
      chatController.isRecordPending = true;
      chatController.clearDataForLazyLoadingForMessages();
      await chatController.getMessages(widget.chatFk!, true);
      // chatController.chats.map((e) => e.isNewlyArrived = false).toList();
      chatController.update();
      setState(() {});
      chatController.markAllMessageRead(widget.chatFk!);
      startShortPolling();
      // chatController.updateActiveChatForUser(widget.chatFk!);
    });
  }

  Widget _buildMessage(String? message, bool isMe, String time, DateTime? diffDate,
      {bool? isMessageRead, String? image}) {
    return Column(
      children: [
        diffDate != null
            ? Container(
                margin: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding),
                width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Expanded(child: Divider()),
                    Container(
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(top: 0, left: 10, right: 10),
                      child: Text(
                        (diffDate.day == DateTime.now().day &&
                                diffDate.month == DateTime.now().month &&
                                diffDate.year == DateTime.now().year)
                            ? "Today"
                            : (diffDate.day == DateTime.now().day - 1 &&
                                    diffDate.month == DateTime.now().month &&
                                    diffDate.year == DateTime.now().year)
                                ? "Yesterday"
                                : global.formatterOnlyDate2.format(diffDate),
                        style: const TextStyle(color: Colors.black, fontSize: 10),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
              )
            : const SizedBox(),
        isMe
            ? Padding(
                padding: const EdgeInsets.only(right: 15, top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        (message != "" && message != null)
                            ? Container(
                                // height: 45,
                                padding: const EdgeInsets.only(top: 15, bottom: 15, left: 20, right: 20),
                                decoration: BoxDecoration(
                                  color: Theme.of(Get.context!).primaryColor,
                                  gradient: global.getCommonGradient(),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(50),
                                    bottomLeft: Radius.circular(50),
                                    topRight: Radius.circular(50),
                                  ),
                                ),
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: MediaQuery.of(Get.context!).size.width * .70),
                                  child: Text(
                                    message,
                                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.2),
                                  ),
                                ))
                            : image != null
                                ? Container(
                                    // padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      border: Border.all(width: 4, color: Theme.of(context).primaryColor),
                                      // color: Theme.of(context).primaryColor,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(25),
                                        bottomLeft: Radius.circular(25),
                                        bottomRight: Radius.circular(25),
                                      ),
                                    ),
                                    height: 350,
                                    width: 250,
                                    child: CachedNetworkImage(
                                      height: null,
                                      imageUrl: image,
                                      progressIndicatorBuilder: (context, url, downloadProgress) =>
                                          Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                                      errorWidget: (context, url, error) => const Icon(Icons.error),
                                      imageBuilder: (context, imageProvider) {
                                        return ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(20),
                                            bottomLeft: Radius.circular(20),
                                            bottomRight: Radius.circular(20),
                                          ),
                                          child: Image.network(
                                            image,
                                            fit: BoxFit.cover,
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                : Container(
                                    color: Colors.red,
                                    height: 10,
                                    width: 10,
                                  ),
                        Padding(
                          padding: const EdgeInsets.only(top: 3, right: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              image != null
                                  ? Padding(
                                      padding: const EdgeInsets.only(right: 2, bottom: 3.5),
                                      child: Icon(
                                        MdiIcons.checkAll,
                                        size: (isMessageRead != null) ? 15 : 12,
                                        color: (isMessageRead != null) ? Colors.green : Colors.grey,
                                      ),
                                    )
                                  : const SizedBox(),
                              Text(
                                time,
                                style:
                                    TextStyle(fontFamily: "Plus Jakarta Sans", fontSize: 12, color: Color(0xFF979491)),
                              ),
                            ],
                          ),
                        )
                      ],
                    )),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 15, top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        (message != "" && message != null)
                            ? Container(
                                constraints: BoxConstraints(maxWidth: MediaQuery.of(Get.context!).size.width * .7),
                                padding: const EdgeInsets.only(top: 15, bottom: 15, left: 20, right: 20),
                                decoration: BoxDecoration(
                                  color: theme.getCommonGreyBGColor(),
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(50),
                                    bottomRight: Radius.circular(50),
                                    topLeft: Radius.circular(50),
                                  ),
                                ),
                                child: Text(
                                  message,
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                      color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                                      height: 1.2),
                                ))
                            : image != null
                                ? Container(
                                    // padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      border: Border.all(width: 4, color: Theme.of(context).primaryColor),
                                      // color: Theme.of(context).primaryColor,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(25),
                                        bottomLeft: Radius.circular(25),
                                        bottomRight: Radius.circular(25),
                                      ),
                                    ),
                                    height: 350,
                                    width: 250,
                                    child: CachedNetworkImage(
                                      height: null,
                                      imageUrl: image,
                                      progressIndicatorBuilder: (context, url, downloadProgress) =>
                                          Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                                      errorWidget: (context, url, error) => const Icon(Icons.error),
                                      imageBuilder: (context, imageProvider) {
                                        return ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(20),
                                            bottomLeft: Radius.circular(20),
                                            bottomRight: Radius.circular(20),
                                          ),
                                          child: Image.network(
                                            image,
                                            fit: BoxFit.cover,
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                : Container(
                                    color: Colors.red,
                                    height: 10,
                                    width: 10,
                                  ),
                        Padding(
                          padding: const EdgeInsets.only(top: 3, left: 5),
                          child: Text(
                            time,
                            style: TextStyle(fontFamily: "Plus Jakarta Sans", fontSize: 12, color: Color(0xFF979491)),
                          ),
                        )
                      ],
                    )),
                  ],
                ),
              )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        print("global.generalPayload " + global.generalPayload.toString());
        if (global.generalPayload != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MainBottomScreen()),
          );
          global.generalPayload = null;
          return false;
        } else {
          if (chatController.chats.isNotEmpty) {
            Get.back(result: {"lastMessage": chatController.chats.first.text});
          } else {
            Get.back();
          }
          return false;
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
            appbarWidget: Padding(
              padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            print("global.generalPayload " + global.generalPayload.toString());
                            if (global.generalPayload != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => MainBottomScreen()),
                              );
                              global.generalPayload = null;
                            } else {
                              if (chatController.chats.isNotEmpty) {
                                Get.back(result: {"lastMessage": chatController.chats.first.text});
                              } else {
                                Get.back();
                              }
                            }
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
                        Padding(
                          padding: const EdgeInsets.only(left: 15),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${widget.userName}",
                                // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                              ),
                              Text(
                                "${widget.compatibilityPercentage?.round().toString()}% compatible",
                                // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                style: TextStyle(
                                    color: Colors.white.withOpacity(
                                      0.7,
                                    ),
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            // deleteChatConfirmationDialog();
                            // global.showOnlyLoaderDialog(context);
                            // await profileController
                            //     .getGeneralProfileDetail(widget.userFk!);
                            // global.hideLoader();
                            Get.to(() => ProfileScreen(
                                  isForAnotherUser: true,
                                  name: widget.userName,
                                  userFK: widget.userFk!,
                                ));
                            // Navigator.of(context).push(MaterialPageRoute(
                            //     builder: (context) => ProfileScreen(
                            //           isForAnotherUser: true,
                            //           name: widget.userName,
                            //           userFK: widget.userFk!,
                            //         )));
                          },
                          child: CircleAvatar(
                            // backgroundColor: const Color(0xFFFAFAFA).withOpacity(0.15),
                            backgroundColor: const Color(0xFF242548),
                            radius: 22,
                            // child: Center(
                            //   child: Image.asset(
                            //     "assets/images/user-remove-red.png",
                            //     height: 21,
                            //     color: Colors.white,
                            //   ),
                            // ),
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        GetBuilder<MatchController>(builder: (matchController) {
                          bool isAlreadyMatch = matchController.allMatches.any((user) => user.matchFk == widget.userFk);
                          return isAlreadyMatch
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: GestureDetector(
                                    onTap: () {
                                      Get.find<BottomNavController>().isBottomBgBlack = false;
                                      Get.find<BottomNavController>().update();
                                      Get.find<MatchController>().currentCompatibilityUserFk = widget.userFk;
                                      Get.to(() => CompatibilityScreen(
                                            otherUserFK: widget.userFk ?? 0,
                                            otherUserName: widget.userName ?? "",
                                            otherUserProfilePic: widget.userProfile ?? "",
                                          ));
                                    },
                                    child: CircleAvatar(
                                      // backgroundColor: const Color(0xFFFAFAFA).withOpacity(0.15),
                                      backgroundColor: const Color(0xFF242548),
                                      radius: 22,
                                      child: Center(
                                        child: Image.asset(
                                          "assets/images/matchWhite.png",
                                          height: 21,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : SizedBox();
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            child: GetBuilder<ChatController>(
              builder: (controller) {
                return chatController.isChatLoaded
                    ? controller.chats.isNotEmpty
                        ? Column(
                            children: [
                              chatController.isMoreDataAvailableForMessage == true && !chatController.isAllDataLoaded
                                  ? Center(
                                      child: Container(
                                        margin: const EdgeInsets.only(top: 10),
                                        height: 20,
                                        width: 20,
                                        child: const CircularProgressIndicator(),
                                      ),
                                    )
                                  : const SizedBox(),
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.only(top: 40, bottom: 100),
                                  width: Get.width,
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    controller: _scrollController,
                                    reverse: true,
                                    itemCount: controller.chats.length,
                                    itemBuilder: (BuildContext context, int index) {
                                      final chat = controller.chats[index];
                                      return _buildMessage(
                                        chat.text,
                                        chat.senderFk == global.user!.userId,
                                        DateFormat().add_jm().format(chat.sentDateTimeUTC ?? DateTime.now()),
                                        index == controller.chats.length - 1
                                            ? chat.sentDateTimeUTC
                                            : (chat.sentDateTimeUTC!.day ==
                                                        controller.chats[index + 1].sentDateTimeUTC!.day &&
                                                    chat.sentDateTimeUTC!.month ==
                                                        controller.chats[index + 1].sentDateTimeUTC!.month &&
                                                    chat.sentDateTimeUTC!.year ==
                                                        controller.chats[index + 1].sentDateTimeUTC!.year)
                                                ? null
                                                : chat.sentDateTimeUTC,
                                        isMessageRead: chat.isReadCompleted ?? false ? true : null,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 30),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    // color: Colors.red,
                                    height: 120,
                                    width: 120,
                                    child: Image.asset(
                                      "assets/images/waveHands.jpg",
                                    ),
                                  ),
                                  Text(
                                    "Say hi",
                                    style: TextStyle(
                                        fontSize: 22,
                                        color: colorController.isDarkMode == false
                                            ? theme.secondaryBlueColor
                                            : Colors.white),
                                  )
                                ],
                              ),
                            ),
                          )
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 30),
                          child: CircularProgressIndicator(),
                        ),
                      );
              },
            )),
        bottomSheet: Container(
          color: Theme.of(context).primaryColorLight,
          padding: EdgeInsets.only(
              left: global.commonPadding + 10, right: global.commonPadding + 10, top: 15, bottom: global.commonPadding),
          child: CommonTextFormField(
            controller: chatController.cMessage,
            // prefixIcon: Container(
            //   height: 20,
            //   width: 20,
            //   child: Center(
            //     child: Image.asset(
            //       "assets/images/plus-circle.png",
            //       height: 20,
            //     ),
            //   ),
            // ),
            borderRadius: 50,
            textCapitalization: TextCapitalization.sentences,
            focusBorderColor: colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767),
            height: 55,
            contentPadding: EdgeInsets.only(top: 15, bottom: 15, left: 15),
            hintText: "Type your message here...",
            suffixIcon: showSendButton
                ? GestureDetector(
                    onTap: () async {
                      // _signalRService.sendMessage("User", "Message");

                      if (chatController.cMessage.text != "") {
                        // showSendButton = false;
                        // setState(() {});
                        chatController.sendMessage(widget.chatFk!, chatController.cMessage.text, widget.userFk!);
                        // showSendButton = true;
                        // setState(() {});
                        _scrollController.animateTo(0, duration: Duration(milliseconds: 500), curve: Curves.bounceIn);
                        chatController.chats.insert(
                            0,
                            Message(
                              text: chatController.cMessage.text,
                              senderFk: global.user!.userId,
                              sentDateTimeUTC: DateTime.now(),
                              isReadCompleted: true,
                              chatFk: widget.chatFk,
                            ));
                        //////////////////////////////////////////////////
                        chatController.cMessage.text = "";
                        chatController.update();
                        setState(() {});
                      }
                    },
                    child: Container(
                      height: 25,
                      width: 25,
                      child: Center(
                        child: Image.asset(
                          colorController.isDarkMode!
                              ? "assets/images/arrow-right-circle-white.png"
                              : "assets/images/arrow-right-circle.png",
                          height: 30,
                        ),
                      ),
                    ),
                  )
                : Container(
                    padding: EdgeInsets.all(15),
                    // color: Colors.red,
                    height: 10,
                    width: 10,
                    child: Center(
                        child: CircularProgressIndicator(
                      color: theme.secondaryBlueColor,
                    )),
                  ),
          ),
        ),
      ),
    );
  }
}
