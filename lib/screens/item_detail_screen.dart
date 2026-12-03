import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/item_model.dart';
import '../services/firestore_service.dart';

class ItemDetailScreen extends StatefulWidget {
  final ItemModel item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _messageController = TextEditingController();
  final _offeredItemController = TextEditingController();
  final _offeredPriceController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _offeredItemController.dispose();
    _offeredPriceController.dispose();
    super.dispose();
  }

  void _showOfferDialog() {
    final isSwap = widget.item.listingType == 'Takas';
    final isSale = widget.item.listingType == 'İkinci El';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isSwap
                        ? 'Takas Teklifi Gönder'
                        : isSale
                        ? 'Satın Alma Teklifi Gönder'
                        : 'Ücretsiz Ürün Talebi',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isSwap) ...[
                    TextField(
                      controller: _offeredItemController,
                      decoration: const InputDecoration(
                        labelText: 'Takasta Ne Teklif Ediyorsun?',
                        hintText: 'Örn: Fizik 1 Ders Kitabı',
                        prefixIcon: Icon(Icons.swap_horiz),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (isSale) ...[
                    TextField(
                      controller: _offeredPriceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Teklif Ettiğin Fiyat (₺)',
                        hintText: widget.item.price?.toStringAsFixed(0) ?? '',
                        prefixIcon: const Icon(Icons.currency_lira),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'İlan Sahibine Notun',
                      hintText: 'Kampüste ne zaman ve nerede buluşabileceğinizi yazın...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _isSending
                        ? null
                        : () async {
                            if (_messageController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Lütfen kısa bir mesaj yazın.'),
                                ),
                              );
                              return;
                            }

                            setModalState(() => _isSending = true);
                            final error = await _firestoreService.sendOffer(
                              item: widget.item,
                              offerType: isSwap
                                  ? 'Takas Teklifi'
                                  : isSale
                                  ? 'Satın Alma Teklifi'
                                  : 'Talep',
                              message: _messageController.text,
                              offeredItemTitle: isSwap
                                  ? _offeredItemController.text
                                  : null,
                              offeredPrice: isSale
                                  ? double.tryParse(
                                      _offeredPriceController.text.trim(),
                                    )
                                  : null,
                            );
                            setModalState(() => _isSending = false);

                            if (!context.mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  error ?? 'Teklifiniz ilan sahibine iletildi!',
                                ),
                                backgroundColor: error != null
                                    ? Colors.red
                                    : Colors.teal,
                              ),
                            );
                          },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Teklifi Gönder'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isOwner = currentUser?.uid == widget.item.ownerId;

    return Scaffold(
      appBar: AppBar(title: Text(widget.item.title)),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 280,
                  child:
                      widget.item.imageUrl != null &&
                          widget.item.imageUrl!.startsWith('http')
                      ? Image.network(widget.item.imageUrl!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.teal.shade50,
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 80,
                            color: Colors.teal,
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(
                            label: Text(widget.item.listingType),
                            backgroundColor: Colors.teal.shade100,
                          ),
                          const SizedBox(width: 8),
                          Chip(label: Text(widget.item.category)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.item.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (widget.item.listingType == 'İkinci El' &&
                          widget.item.price != null)
                        Text(
                          '${widget.item.price!.toStringAsFixed(0)} ₺',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      if (widget.item.listingType == 'Takas' &&
                          (widget.item.wantedInReturn?.isNotEmpty ?? false))
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.swap_horiz, color: Colors.teal),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Takas Karşılığı İstenen: ${widget.item.wantedInReturn}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      const Text(
                        'Açıklama',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.item.description,
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),
                      const Divider(height: 32),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Colors.teal,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          widget.item.ownerName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${widget.item.university} • Durum: ${widget.item.condition}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: isOwner
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _showOfferDialog,
                  icon: const Icon(Icons.send),
                  label: Text(
                    widget.item.listingType == 'Takas'
                        ? 'Takas Teklifi Gönder'
                        : 'İlan Sahibine Ulaş / Teklif Ver',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
    );
  }
}
