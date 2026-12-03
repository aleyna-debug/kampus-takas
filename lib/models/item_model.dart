import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String university;
  final String title;
  final String description;
  final String category;
  final String listingType; // 'Takas', 'Satılık', 'Ücretsiz'
  final double price;
  final String wantedItem;
  final String imageBase64;
  final bool isAvailable;
  final DateTime createdAt;

  ItemModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.university,
    required this.title,
    required this.description,
    required this.category,
    required this.listingType,
    this.price = 0.0,
    this.wantedItem = '',
    this.imageBase64 = '',
    this.isAvailable = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'university': university,
      'title': title,
      'description': description,
      'category': category,
      'listingType': listingType,
      'price': price,
      'wantedItem': wantedItem,
      'imageBase64': imageBase64,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ItemModel(
      id: documentId,
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      university: map['university'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'Diğer',
      listingType: map['listingType'] ?? 'Takas',
      price: (map['price'] ?? 0.0).toDouble(),
      wantedItem: map['wantedItem'] ?? '',
      imageBase64: map['imageBase64'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
