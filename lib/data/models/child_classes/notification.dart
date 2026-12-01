import 'package:stalkbook/domain/entities/notification_check.dart';

// ignore: must_be_immutable
class CustomNotification extends NotificationCheck {
  String notificationUid;
  String text;

  String time;
  String personalUserName;
  String postImageUrl;
  String personalProfileImageUrl;
  String senderName;
  bool isThatMessage;
  bool isThatGroup;
  String chatId;
  CustomNotification({
    required this.text,
    required super.senderId,
    super.postId,
    required this.time,
    required super.receiverId,
    super.isThatPost,
    super.isThatLike,
    this.postImageUrl = "",
    required this.personalUserName,
    this.notificationUid = "",
    required this.personalProfileImageUrl,
    required this.senderName,
    this.isThatMessage = false,
    this.isThatGroup = false,
    this.chatId = "",
  });
  static CustomNotification fromJson(Map<String, dynamic>? snap) {
    return CustomNotification(
      notificationUid: snap?["notificationUid"] ?? "",
      text: snap?["text"] ?? "",
      time: snap?["time"] ?? "",
      receiverId: snap?["receiverId"] ?? "",
      personalUserName: snap?["personalUserName"] ?? "",
      postImageUrl: snap?["postImageUrl"] ?? "",
      personalProfileImageUrl: snap?["personalProfileImageUrl"] ?? "",
      isThatPost: snap?["isThatPost"] ?? true,
      postId: snap?["postId"] ?? "",
      senderId: snap?["senderId"] ?? "",
      isThatLike: snap?["isThatLike"] ?? true,
      senderName: snap?["senderName"] ?? "",
      isThatMessage: snap?["isThatMessage"] ?? false,
      isThatGroup: snap?["isThatGroup"] ?? false,
      chatId: snap?["chatId"] ?? "",
    );
  }

  Map<String, dynamic> toMap() => {
        "text": text,
        "time": time,
        "receiverId": receiverId,
        "personalUserName": personalUserName,
        "postImageUrl": postImageUrl,
        "isThatPost": isThatPost,
        "personalProfileImageUrl": personalProfileImageUrl,
        "postId": postId,
        "senderId": senderId,
        "isThatLike": isThatLike,
        "senderName": senderName,
        "isThatMessage": isThatMessage,
        "isThatGroup": isThatGroup,
        "chatId": chatId,
      };
}
