import 'package:cloud_firestore/cloud_firestore.dart';

class OfferModel {
  final String id;
  final String itemId;
  final String itemTitle;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String offerType;
  final String message;
  final String? offeredItemTitle;
  final double? offeredPrice;
  final String status;
  final DateTime createdAt;

  OfferModel({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.offerType,
    required this.message,
    this.offeredItemTitle,
    this.offeredPrice,
    this.status = 'Bekliyor',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemTitle': itemTitle,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'offerType': offerType,
      'message': message,
      'offeredItemTitle': offeredItemTitle,
      'offeredPrice': offeredPrice,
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
      senderName: map['senderName'] ?? 'Öğrenci',
      receiverId: map['receiverId'] ?? '',
      offerType: map['offerType'] ?? 'Takas Teklifi',
      message: map['message'] ?? '',
      offeredItemTitle: map['offeredItemTitle'],
      offeredPrice: (map['offeredPrice'] as num?)?.toDouble(),
      status: map['status'] ?? 'Bekliyor',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
