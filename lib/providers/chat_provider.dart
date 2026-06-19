import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message_model.dart';
import '../models/chat_room_model.dart';

class ChatProvider extends ChangeNotifier {
  Stream<List<ChatMessageModel>> getUserMessages(String userId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
            .toList());
  }

  Stream<List<ChatRoomModel>> getAllChatRooms() {
    return FirebaseFirestore.instance
        .collection('chats')
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ChatRoomModel.fromMap(d.id, d.data()))
            .toList());
  }

  Stream<List<ChatMessageModel>> getChatMessages(String chatId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
            .toList());
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
  }) async {
    final msgRef = FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();

    final batch = FirebaseFirestore.instance.batch();

    batch.set(msgRef, {
      'messageId': msgRef.id,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    final roomRef = FirebaseFirestore.instance.collection('chats').doc(chatId);
    batch.update(roomRef, {
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'isRead': senderRole == 'admin',
      if (senderRole == 'admin') 'userUnread': FieldValue.increment(1),
    });

    await batch.commit();
  }

  Future<void> markAsRead(String chatId, String role) async {
    final ref = FirebaseFirestore.instance.collection('chats').doc(chatId);
    if (role == 'admin') {
      await ref.update({'isRead': true});
    } else {
      await ref.update({'userUnread': 0});
    }
  }

  Stream<int> getAdminUnreadCount() {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> getUserUnreadCount(String userId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(userId)
        .snapshots()
        .map((s) => s.data()?['userUnread'] as int? ?? 0);
  }

  Future<void> ensureChatRoom({
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    final ref = FirebaseFirestore.instance.collection('chats').doc(userId);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'chatId': userId,
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'adminId': null,
        'adminName': null,
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'isRead': true,
        'userUnread': 0,
        'isArchived': false,
      });
    }
  }

  Future<void> archiveChatRoom(String chatId, bool archive) async {
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .update({'isArchived': archive});
  }
}