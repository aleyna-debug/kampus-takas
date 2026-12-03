import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final userEmail = authService.currentUser?.email ?? 'Öğrenci';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kampüs Takas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user, size: 64, color: Colors.teal),
            const SizedBox(height: 16),
            Text(
              'Hoş geldin, $userEmail',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'İlan vitrini ve ürün ekleme ekranı bir sonraki adımda eklenecek.',
            ),
          ],
        ),
      ),
    );
  }
}
