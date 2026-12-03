import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/item_model.dart';
import '../models/offer_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String?> addItem({
    required String title,
    required String description,
    required String category,
    required String condition,
    required String listingType,
    double? price,
    String? wantedInReturn,
    String? imageUrl,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'Oturum açık değil.';

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};

      final docRef = _firestore.collection('items').doc();
      final newItem = ItemModel(
        id: docRef.id,
        ownerId: user.uid,
        ownerName: userData['fullName'] ?? 'Öğrenci',
        university: userData['university'] ?? 'Belirtilmedi',
        title: title.trim(),
        description: description.trim(),
        category: category,
        condition: condition,
        listingType: listingType,
        price: price,
        wantedInReturn: wantedInReturn?.trim(),
        imageUrl: imageUrl?.trim(),
        createdAt: DateTime.now(),
      );

      await docRef.set(newItem.toMap());
      return null;
    } catch (e) {
      return 'İlan eklenirken hata oluştu: $e';
    }
  }

  Stream<List<ItemModel>> getItemsStream() {
    return _firestore
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ItemModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<void> deleteItem(String itemId) async {
    await _firestore.collection('items').doc(itemId).delete();
  }

  Future<String?> sendOffer({
    required ItemModel item,
    required String offerType,
    required String message,
    String? offeredItemTitle,
    double? offeredPrice,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'Oturum açık değil.';
      if (user.uid == item.ownerId)
        return 'Kendi ilanınıza teklif gönderemezsiniz.';

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};

      final docRef = _firestore.collection('offers').doc();
      final offer = OfferModel(
        id: docRef.id,
        itemId: item.id,
        itemTitle: item.title,
        senderId: user.uid,
        senderName: userData['fullName'] ?? 'Öğrenci',
        receiverId: item.ownerId,
        offerType: offerType,
        message: message.trim(),
        offeredItemTitle: offeredItemTitle?.trim(),
        offeredPrice: offeredPrice,
        createdAt: DateTime.now(),
      );

      await docRef.set(offer.toMap());
      return null;
    } catch (e) {
      return 'Teklif gönderilirken hata oluştu: $e';
    }
  }

  Stream<List<OfferModel>> getIncomingOffersStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return _firestore
        .collection('offers')
        .where('receiverId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => OfferModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> updateOfferStatus(String offerId, String status) async {
    await _firestore.collection('offers').doc(offerId).update({
      'status': status,
    });
  }
}
