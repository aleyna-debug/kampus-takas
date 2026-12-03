import 'package:cloud_firestore/cloud_firestore.dart';

class OfferModel {
  final String id;
  final String itemId;
  final String itemTitle;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String offeredItemTitle;
  final String message;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;

  OfferModel({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.offeredItemTitle,
    this.message = '',
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'itemTitle': itemTitle,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'offeredItemTitle': offeredItemTitle,
      'message': message,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory OfferModel.fromMap(Map<String, dynamic> map, String documentId) {
    return OfferModel(
      id: documentId,
      itemId: map['itemId'] ?? '',
      itemTitle: map['itemTitle'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      receiverId: map['receiverId'] ?? '',
      offeredItemTitle: map['offeredItemTitle'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
