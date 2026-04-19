//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/models/chat_model.dart';
import 'package:onneai_app/models/message_model.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;

class ChatController extends GetxController {
  APIHelper apiHelper = APIHelper();
  List<Chat> userChats = [];
  // New list to store all chats for checking existing chats
  List<Chat> allChats = [];
  Chat singleChatUser = Chat();
  @override
  void onInit() async {
    super.onInit();
    // Initialize allChats with all existing chats
    getAllChats();
  }

  // Method to fetch all chats and populate allChats list
  Future<void> getAllChats() async {
    try {
      print("🔥🔥🔥 getAllChats() called from ChatController.onInit() at ${DateTime.now()} 🔥🔥🔥");
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getChatList().then((result) {
            if (result.errorId == 0 && result.data != null) {
              allChats.clear(); // Clear existing data
              allChats.addAll(result.data);
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - getAllChats():$e");
    }
  }

  // Method to refresh allChats list
  Future<void> refreshAllChats() async {
    await getAllChats();
  }

  // Method to check if allChats needs refresh
  Future<void> ensureAllChatsLoaded() async {
    // If allChats is empty, refresh it
    if (allChats.isEmpty) {
      await refreshAllChats();
    }
  }

  // Method to add a chat to allChats list immediately
  void addChatToAllChats(Chat newChat) {
    // Check if chat already exists to avoid duplicates
    if (!allChats.any((chat) => chat.chatId == newChat.chatId)) {
      allChats.add(newChat);
      update();
    }
  }

  // Method to find existing chat between two users
  Chat? findChatBetweenUsers(int currentUserId, int otherUserId) {
    try {
      return allChats.firstWhere(
        (chat) =>
            (chat.user1Fk == currentUserId && chat.user2Fk == otherUserId) ||
            (chat.user1Fk == otherUserId && chat.user2Fk == currentUserId),
      );
    } catch (e) {
      return null; // No chat found
    }
  }

  bool isDataActuallyLoadingForFirstTime = false;
  bool isDataActuallyLoadingForFirstTimeForMessages = false;
  bool isChatInitLoaded = false;
  int pageNumber = 1;
  bool isRecordPending = true;

  clearDataForLazyLoading() {
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;
    userChats.clear();
    // cSearch.text = "";
    // update();
  }

  clearDataForLazyLoadingForMessages() {
    isAllDataLoadedForMessage = false;
    isDataActuallyLoadingForFirstTimeForMessages = false;
    isMoreDataAvailableForMessage = false;
    // userChats.clear();
    // cSearch.text = "";
    // update();
  }

  List<Message> chats = [
    Message(
      text: "Hello Brother",
      createdAt: DateTime.now(),
      isReadCompleted: false,
      senderFk: global.user!.userId,
    ),
    Message(
      text: "Hello Brother 2",
      createdAt: DateTime.now(),
      isReadCompleted: false,
      senderFk: null,
    ),
  ];

  TextEditingController cMessage = TextEditingController();

  bool isMoreDataAvailable = false;
  bool isAllDataLoaded = false;
  bool isMoreDataAvailableForMessage = false;
  bool isAllDataLoadedForMessage = false;
  bool isChatLoaded = false;
  bool isChatUserLoaded = false;
  bool isBackgroundRefreshing = false; // Track background data refresh state
  int unreadMessageCount = 0;

  Future<void> deleteChat(int chatFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.removeChat(chatFk).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(Text("Success! Chat deleted!."), true);
              userChats.removeWhere(
                (element) => element.chatId == chatFk,
              );
              update();
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - deleteChat():$e");
    }
  }

  Future<void> markAllMessageRead(int chatFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.markAllMessageAsRead(chatFk).then((result) async {
            print("markAllMessageAsRead's errorId reponse : " + result.errorId.toString());
            if (result.errorId == 0) {
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - markAllMessageRead():$e");
    }
  }

  Future<void> addChat(int user2Fk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.addChat(user2Fk).then((result) async {
            if (result.errorId == 0) {
              await getChatByUsers(global.user!.userId!, user2Fk);
              // Add the new chat to allChats list if it was created successfully
              if (singleChatUser.chatId != null) {
                addChatToAllChats(singleChatUser);
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - addChat():$e");
    }
  }

  Future<void> getMessages(int chatFk, bool isShowLoader) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          if (isShowLoader) {
            isChatLoaded = false;
            update();
          }
          // do {
          //   List<Message>? _tMessageList = await getMessages2(chatFk);
          //   if (_tMessageList == null) {
          //     isRecordPending = false;
          //   } else {
          //     pageNumber++;
          //     chats.addAll(_tMessageList);
          //   }
          // } while (isRecordPending);
          await apiHelper.getMessages(chatFk, pageSize: 20, pageNumber: pageNumber).then((result) {
            if (result.errorId == 0) {
              if (result.data != null) {
                List<Message> tempMessages = [];
                tempMessages = result.data;
                tempMessages.map((e) => e.isNewlyArrived = true).toList();
                chats.addAll(tempMessages);
              } else {
                chats.addAll([]);
                isMoreDataAvailableForMessage = false;
                isAllDataLoadedForMessage = true;
                // update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isShowLoader) {
              isChatLoaded = true;
              update();
            }
          });
          if (isShowLoader) {
            isChatLoaded = true;
            update();
          }
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - getMessages():" + e.toString());
    }
  }

  Future<List<Message>?> getMessages2(int chatFk) async {
    try {
      List<Message> _tMessageList = [];
      await apiHelper.getMessages(chatFk, pageSize: 500, pageNumber: pageNumber).then((result) {
        if (result != null) {
          if (result.errorId == 0) {
            _tMessageList = result.data;
          } else {
            if (result.errorMessage != null) {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          }
        }
      });
      return _tMessageList;
    } catch (e) {
      print("Exception - ChatScreen4.dart - _getMessages(): " + e.toString());
      return null;
    }
  }

  Future<void> getRecursiveMessages(int chatFk, bool isShowLoader) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          if (isShowLoader) {
            isChatLoaded = false;
            // update();
          }
          await apiHelper.getMessages(chatFk).then((result) {
            if (result.errorId == 0) {
              if (result.data != null) {
                List<Message> tempChats = [];
                // tempChats.addAll(result.data);
                for (var i = 0; i < result.data.length; i++) {
                  tempChats.insert(0, result.data[i]);
                }
                for (var i = 0; i < tempChats.length; i++) {
                  if (tempChats[i].sentDateTimeUTC!.isAfter(chats.first.sentDateTimeUTC!)) {
                    // Check for duplicate: skip if a message with same text and sender
                    // already exists (e.g. from optimistic insert)
                    bool isDuplicate = chats.any((existingMsg) =>
                        existingMsg.text == tempChats[i].text &&
                        existingMsg.senderFk == tempChats[i].senderFk &&
                        existingMsg.sentDateTimeUTC != null &&
                        tempChats[i].sentDateTimeUTC != null &&
                        existingMsg.sentDateTimeUTC!.difference(tempChats[i].sentDateTimeUTC!).inSeconds.abs() < 30);
                    if (!isDuplicate) {
                      tempChats[i].isNewlyArrived = true;
                      chats.insert(0, tempChats[i]);
                    }
                  }
                }
              } else {
                // chats.addAll([]);
                // isMoreDataAvailableForMessage = false;
                // isAllDataLoadedForMessage = true;
                // update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isShowLoader) {
              isChatLoaded = true;
              // update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - getRecursiveMessages():" + e.toString());
    }
  }

  Future<void> sendMessage(int chatFk, String message, int receipentFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.sendMessage(chatFk, message, receipentFk).then((result) {
            if (result.errorId == 0) {
              // Message is already added optimistically by the UI (chat_detail_screen.dart),
              // so we don't insert it again here to avoid duplicates.
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(result.errorMessage ?? "", false);
              }
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - sendMessage():" + e.toString());
    }
  }

  Future<void> updateActiveChatForUser(int chatFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.updateActiveChatForUser(chatFk).then((result) {
            if (result.errorId == 0) {
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(result.errorMessage ?? "", false);
              }
            }
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - updateActiveChatForUser():" + e.toString());
    }
  }

  Future<void> getChatList(bool? isLoaderRequired) async {
    try {
      print("🔥🔥🔥 getChatList API CALLED at ${DateTime.now()} 🔥🔥🔥");
      await global.checkBody().then((result) async {
        if (result) {
          if (isLoaderRequired != null && isLoaderRequired == true) {
            isChatUserLoaded = false;
            update();
          }
          await apiHelper.getChatList().then((result) {
            if (result.errorId == 0) {
              if (result.data != null) {
                userChats.addAll(result.data);
                update();
              } else {
                userChats.addAll([]);
                isMoreDataAvailable = false;
                isAllDataLoaded = true;
                update();
              }
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(result.errorMessage ?? "", false);
              }
            }

            if (isLoaderRequired != null && isLoaderRequired == true) {
              isChatUserLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - _autoLocation():" + e.toString());
    }
  }

  Future<void> getChatByUsers(int user1Fk, int user2Fk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          // global.showOnlyLoaderDialog(Get.context);
          await apiHelper.getChatByUsers(user1Fk, user2Fk).then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // global.hideLoader();
                singleChatUser = result.data;
                // navigate to chat detail
              } else {
                singleChatUser = Chat();
              }
            } else {
              // global.hideLoader();
              if (result.errorMessage != null) {
                global.showSnackBar(result.errorMessage ?? "", false);
              }
            }

            isChatUserLoaded = true;
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - chat_controller.dart - getChatByUsers():" + e.toString());
    }
  }

  // Method to remove chat if user is blocked
  void removeChatIfUserBlocked(int blockedUserId) {
    try {
      // Remove from userChats list
      userChats.removeWhere((chat) => 
          chat.user1Fk == blockedUserId || chat.user2Fk == blockedUserId);
      
      // Remove from allChats list
      allChats.removeWhere((chat) => 
          chat.user1Fk == blockedUserId || chat.user2Fk == blockedUserId);
      
      // Clear current single chat if it's with the blocked user
      if (singleChatUser.user1Fk == blockedUserId || singleChatUser.user2Fk == blockedUserId) {
        singleChatUser = Chat();
        chats.clear(); // Clear messages for this chat
      }
      
      update();
      print("Removed chat with blocked user: $blockedUserId");
    } catch (e) {
      print("Exception - chat_controller.dart - removeChatIfUserBlocked(): $e");
    }
  }
}
