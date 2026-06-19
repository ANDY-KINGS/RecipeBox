import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String chatId;
  final String userId;
  final String userName;
  final String userEmail;
  final String? adminId;
  final String? adminName;
  final String lastMessage;
  final DateTime lastMessageAt;
  final bool isRead;
  final int userUnread;
  final bool isArchived;

  const ChatRoomModel({
    required this.chatId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.adminId,
    this.adminName,
    this.lastMessage = '',
    required this.lastMessageAt,
    this.isRead = true,
    this.userUnread = 0,
    this.isArchived = false,
  });

  factory ChatRoomModel.fromMap(String id, Map<String, dynamic> map) {
    return ChatRoomModel(
      chatId: id,
      userId: (map['userId'] as String?) ?? '',
      userName: (map['userName'] as String?) ?? '',
      userEmail: (map['userEmail'] as String?) ?? '',
      adminId: map['adminId'] as String?,
      adminName: map['adminName'] as String?,
      lastMessage: (map['lastMessage'] as String?) ?? '',
      lastMessageAt:
          (map['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: (map['isRead'] as bool?) ?? true,
      userUnread: (map['userUnread'] as num?)?.toInt() ?? 0,
      isArchived: (map['isArchived'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'adminId': adminId,
      'adminName': adminName,
      'lastMessage': lastMessage,
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'isRead': isRead,
      'userUnread': userUnread,
      'isArchived': isArchived,
    };
  }
}