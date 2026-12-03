import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String university;
  final String title;
  final String description;
  final String category;
  final String condition;
  final String listingType; // 'Takas', 'İkinci El', 'Ücretsiz / Hediye'
  final double? price;
  final String? wantedInReturn;
  final String? imageUrl;
  final DateTime createdAt;

  ItemModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.university,
    required this.title,
    required this.description,
    required this.category,
    required this.condition,
    required this.listingType,
    this.price,
    this.wantedInReturn,
    this.imageUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'university': university,
      'title': title,
      'description': description,
      'category': category,
      'condition': condition,
      'listingType': listingType,
      'price': price,
      'wantedInReturn': wantedInReturn,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ItemModel(
      id: documentId,
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? 'Öğrenci',
      university: map['university'] ?? 'Belirtilmedi',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'Diğer',
      condition: map['condition'] ?? 'İyi Durumda',
      listingType: map['listingType'] ?? 'Takas',
      price: (map['price'] as num?)?.toDouble(),
      wantedInReturn: map['wantedInReturn'],
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
