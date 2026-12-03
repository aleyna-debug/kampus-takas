import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_language.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.currentLang,
      builder: (context, lang, _) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLanguage.t('admin_panel')),
              bottom: TabBar(
                tabs: [
                  Tab(
                    icon: const Icon(Icons.inventory_2_outlined),
                    text: AppLanguage.t('items_tab'),
                  ),
                  Tab(
                    icon: const Icon(Icons.people_outline),
                    text: AppLanguage.t('users_tab'),
                  ),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // 1. SEKME: TÜM İLANLAR YÖNETİMİ
                StreamBuilder<List<ItemModel>>(
                  stream: firestoreService.getItemsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return const Center(
                        child: Text('Sistemde kayıtlı ilan yok.'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade100,
                              child: const Icon(
                                Icons.shopping_bag,
                                color: Colors.teal,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${item.ownerName} • ${item.university}\n${AppLanguage.translateListingType(item.listingType)} - ${AppLanguage.translateCategory(item.category)}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: AppLanguage.t('delete_item_confirm'),
                              icon: const Icon(
                                Icons.delete_forever,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                await firestoreService.deleteItem(item.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '"${item.title}" yönetici tarafından silindi.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                // 2. SEKME: KULLANICI & ROL YÖNETİMİ
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text('Kayıtlı kullanıcı yok.'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final fullName = data['fullName'] ?? 'İsimsiz';
                        final email = data['email'] ?? '';
                        final university = data['university'] ?? '';
                        final role = data['role'] ?? 'student';
                        final isAdmin = role == 'admin';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isAdmin
                                  ? Colors.deepPurple
                                  : Colors.teal,
                              child: Icon(
                                isAdmin
                                    ? Icons.admin_panel_settings
                                    : Icons.person,
                                color: Colors.white,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isAdmin
                                        ? Colors.deepPurple.shade50
                                        : Colors.teal.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isAdmin
                                        ? AppLanguage.t('role_admin')
                                        : AppLanguage.t('role_student'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isAdmin
                                          ? Colors.deepPurple
                                          : Colors.teal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text('$email\n$university'),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'toggle_role') {
                                  final newRole = isAdmin ? 'student' : 'admin';
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(doc.id)
                                      .update({'role': newRole});
                                } else if (value == 'delete_user') {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(doc.id)
                                      .delete();
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'toggle_role',
                                  child: Text(
                                    isAdmin
                                        ? AppLanguage.t('make_student')
                                        : AppLanguage.t('make_admin'),
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete_user',
                                  child: Text(
                                    'Kullanıcıyı Sil',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
