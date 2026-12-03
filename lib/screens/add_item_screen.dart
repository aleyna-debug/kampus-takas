import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../utils/constants.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _wantedController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  // 'Tümü' hariç kategoriler
  final List<String> _selectableCategories = AppConstants.itemCategories
      .where((c) => c != 'Tümü')
      .toList();

  late String _selectedCategory;
  String _selectedCondition = AppConstants.itemConditions[1];
  String _listingType = 'Takas'; // 'Takas', 'İkinci El', 'Ücretsiz / Hediye'
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _selectableCategories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _wantedController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _submitItem() async {
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen ilan başlığı ve açıklamasını girin.'),
        ),
      );
      return;
    }

    double? parsedPrice;
    if (_listingType == 'İkinci El') {
      parsedPrice = double.tryParse(
        _priceController.text.trim().replaceAll(',', '.'),
      );
      if (parsedPrice == null || parsedPrice <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen geçerli bir fiyat girin.')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    final error = await _firestoreService.addItem(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      condition: _selectedCondition,
      listingType: _listingType,
      price: parsedPrice,
      wantedInReturn: _listingType == 'Takas' ? _wantedController.text : null,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İlanınız başarıyla vitrine eklendi!'),
          backgroundColor: Colors.teal,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni İlan Ekle')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'İlan Türü',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Takas',
                      label: Text('Takas'),
                      icon: Icon(Icons.swap_horiz),
                    ),
                    ButtonSegment(
                      value: 'İkinci El',
                      label: Text('İkinci El'),
                      icon: Icon(Icons.sell_outlined),
                    ),
                    ButtonSegment(
                      value: 'Ücretsiz / Hediye',
                      label: Text('Hediye'),
                      icon: Icon(Icons.volunteer_activism_outlined),
                    ),
                  ],
                  selected: {_listingType},
                  onSelectionChanged: (newSelection) {
                    setState(() => _listingType = newSelection.first);
                  },
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText:
                        'İlan Başlığı (Örn: Algoritma ve Programlama Kitabı)',
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: _selectableCategories.map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCondition,
                  decoration: const InputDecoration(
                    labelText: 'Ürün Durumu',
                    prefixIcon: Icon(Icons.verified_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.itemConditions.map((cond) {
                    return DropdownMenuItem(value: cond, child: Text(cond));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCondition = val);
                  },
                ),
                const SizedBox(height: 16),
                if (_listingType == 'Takas') ...[
                  TextField(
                    controller: _wantedController,
                    decoration: const InputDecoration(
                      labelText: 'Karşılığında Ne İstersin? (Opsiyonel)',
                      hintText:
                          'Örn: Veri Yapıları kitabı, termos veya açık teklif',
                      prefixIcon: Icon(Icons.swap_calls),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_listingType == 'İkinci El') ...[
                  TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Fiyat (₺)',
                      prefixIcon: Icon(Icons.currency_lira),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama',
                    hintText: 'Ürünün detaylarını, teslim noktasını (kampüs/yurt vb.) yazın...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Görsel Bağlantısı / URL (Opsiyonel)',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _submitItem,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.publish),
                  label: const Text(
                    'İlanı Yayınla',
                    style: TextStyle(fontSize: 16),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
