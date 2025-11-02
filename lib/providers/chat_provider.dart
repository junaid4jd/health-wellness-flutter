import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/user_model.dart';

class ChatProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  List<ChatConversation> _conversations = [];
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _currentConversationId;
  String? _errorMessage;

  // Getters
  List<ChatConversation> get conversations => _conversations;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  String? get currentConversationId => _currentConversationId;
  String? get errorMessage => _errorMessage;

  int get unreadCount {
    return _conversations
        .where((c) => c.unreadCount > 0)
        .fold(0, (sum, c) => sum + c.unreadCount);
  }

  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadConversations();
    }
  }

  Future<void> _loadConversations() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // TODO: Replace with Firebase query
      _conversations = [
        ChatConversation(
          id: '1',
          userId: _currentUser!.uid,
          otherUserId: 'doctor1',
          otherUserName: 'Dr. Sarah Smith',
          otherUserRole: 'doctor',
          lastMessage: 'How are you feeling today?',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
          unreadCount: 2,
        ),
        ChatConversation(
          id: '2',
          userId: _currentUser!.uid,
          otherUserId: 'doctor2',
          otherUserName: 'Dr. Mike Johnson',
          otherUserRole: 'doctor',
          lastMessage: 'Your test results look good',
          lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
          unreadCount: 0,
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadMessages(String conversationId) async {
    _currentConversationId = conversationId;
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      // TODO: Replace with Firebase query
      _messages = [
        ChatMessage(
          id: '1',
          conversationId: conversationId,
          senderId: 'doctor1',
          message: 'Hello! How are you feeling today?',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: true,
        ),
        ChatMessage(
          id: '2',
          conversationId: conversationId,
          senderId: _currentUser!.uid,
          message:
              'Hi Doctor! I\'m feeling much better after taking the medicine.',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: true,
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> sendMessage(String conversationId, String message) async {
    try {
      final newMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: _currentUser!.uid,
        message: message,
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Add to local list immediately
      _messages.add(newMessage);
      notifyListeners();

      // TODO: Send to Firebase
      await Future.delayed(const Duration(milliseconds: 300));

      // Update conversation's last message
      final conversationIndex =
          _conversations.indexWhere((c) => c.id == conversationId);
      if (conversationIndex != -1) {
        _conversations[conversationIndex] = ChatConversation(
          id: _conversations[conversationIndex].id,
          userId: _conversations[conversationIndex].userId,
          otherUserId: _conversations[conversationIndex].otherUserId,
          otherUserName: _conversations[conversationIndex].otherUserName,
          otherUserRole: _conversations[conversationIndex].otherUserRole,
          lastMessage: message,
          lastMessageTime: DateTime.now(),
          unreadCount: _conversations[conversationIndex].unreadCount,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> markConversationAsRead(String conversationId) async {
    try {
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        _conversations[index] = ChatConversation(
          id: _conversations[index].id,
          userId: _conversations[index].userId,
          otherUserId: _conversations[index].otherUserId,
          otherUserName: _conversations[index].otherUserName,
          otherUserRole: _conversations[index].otherUserRole,
          lastMessage: _conversations[index].lastMessage,
          lastMessageTime: _conversations[index].lastMessageTime,
          unreadCount: 0,
        );
        notifyListeners();
      }

      // TODO: Update in Firebase
    } catch (e) {
      rethrow;
    }
  }

  ChatConversation? getConversationById(String id) {
    try {
      return _conversations.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearMessages() {
    _messages.clear();
    _currentConversationId = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

class ChatConversation {
  final String id;
  final String userId;
  final String otherUserId;
  final String otherUserName;
  final String otherUserRole;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatConversation({
    required this.id,
    required this.userId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserRole,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'otherUserId': otherUserId,
      'otherUserName': otherUserName,
      'otherUserRole': otherUserRole,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'unreadCount': unreadCount,
    };
  }

  factory ChatConversation.fromMap(Map<String, dynamic> map) {
    return ChatConversation(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      otherUserId: map['otherUserId'] ?? '',
      otherUserName: map['otherUserName'] ?? '',
      otherUserRole: map['otherUserRole'] ?? 'patient',
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: DateTime.parse(map['lastMessageTime']),
      unreadCount: map['unreadCount'] ?? 0,
    );
  }
}

class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String? attachmentUrl;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.message,
    required this.timestamp,
    required this.isRead,
    this.attachmentUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'attachmentUrl': attachmentUrl,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      conversationId: map['conversationId'] ?? '',
      senderId: map['senderId'] ?? '',
      message: map['message'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      isRead: map['isRead'] ?? false,
      attachmentUrl: map['attachmentUrl'],
    );
  }
}
