import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final String type; // 'text', 'image', 'health_data'
  final List<String> readBy;
  final String? imageUrl;
  final HealthDataShare? healthData;

  ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.type = 'text',
    required this.readBy,
    this.imageUrl,
    this.healthData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'type': type,
      'readBy': readBy,
      'imageUrl': imageUrl,
      'healthData': healthData?.toMap(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map, String documentId) {
    return ChatMessage(
      id: documentId,
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      text: map['text'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      type: map['type'] ?? 'text',
      readBy: List<String>.from(map['readBy'] ?? []),
      imageUrl: map['imageUrl'],
      healthData: map['healthData'] != null
          ? HealthDataShare.fromMap(map['healthData'])
          : null,
    );
  }

  bool isReadBy(String userId) {
    return readBy.contains(userId);
  }
}

class HealthDataShare {
  final String type; // 'bp', 'sugar', 'sleep', 'medicine_list', 'full_report'
  final Map<String, dynamic> data;
  final String summary;

  HealthDataShare({
    required this.type,
    required this.data,
    required this.summary,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'data': data,
      'summary': summary,
    };
  }

  factory HealthDataShare.fromMap(Map<String, dynamic> map) {
    return HealthDataShare(
      type: map['type'] ?? '',
      data: Map<String, dynamic>.from(map['data'] ?? {}),
      summary: map['summary'] ?? '',
    );
  }
}

class Chat {
  final String id;
  final List<String> participants;
  final Map<String, ParticipantInfo> participantsInfo;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final Map<String, int> unreadCount;
  final DateTime createdAt;

  Chat({
    required this.id,
    required this.participants,
    required this.participantsInfo,
    this.lastMessage,
    this.lastMessageTime,
    required this.unreadCount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participants': participants,
      'participantsInfo':
      participantsInfo.map((key, value) => MapEntry(key, value.toMap())),
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime != null
          ? Timestamp.fromDate(lastMessageTime!)
          : null,
      'unreadCount': unreadCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Chat.fromMap(Map<String, dynamic> map, String documentId) {
    return Chat(
      id: documentId,
      participants: List<String>.from(map['participants'] ?? []),
      participantsInfo: (map['participantsInfo'] as Map<String, dynamic>)
          .map((key, value) =>
          MapEntry(key, ParticipantInfo.fromMap(value))),
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? (map['lastMessageTime'] as Timestamp).toDate()
          : null,
      unreadCount: Map<String, int>.from(map['unreadCount'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? 0;
  }

  ParticipantInfo? getOtherParticipant(String currentUserId) {
    final otherUserId = participants.firstWhere(
          (id) => id != currentUserId,
      orElse: () => '',
    );
    return otherUserId.isNotEmpty ? participantsInfo[otherUserId] : null;
  }
}

class ParticipantInfo {
  final String name;
  final String? photoUrl;
  final String role; // 'patient', 'doctor'

  ParticipantInfo({
    required this.name,
    this.photoUrl,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'photoUrl': photoUrl,
      'role': role,
    };
  }

  factory ParticipantInfo.fromMap(Map<String, dynamic> map) {
    return ParticipantInfo(
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      role: map['role'] ?? 'patient',
    );
  }
}

class DoctorConnection {
  final String id;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final String status; // 'pending', 'active', 'rejected'
  final DateTime createdAt;
  final DateTime? acceptedAt;

  DoctorConnection({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    this.status = 'pending',
    required this.createdAt,
    this.acceptedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'patientName': patientName,
      'doctorName': doctorName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
    };
  }

  factory DoctorConnection.fromMap(Map<String, dynamic> map,
      String documentId) {
    return DoctorConnection(
      id: documentId,
      patientId: map['patientId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorName: map['doctorName'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      acceptedAt: map['acceptedAt'] != null
          ? (map['acceptedAt'] as Timestamp).toDate()
          : null,
    );
  }
}
