import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _customUniversityController = TextEditingController();
  final _customDepartmentController = TextEditingController();
  final AuthService _authService = AuthService();

  String? _selectedUniversity;
  String? _selectedDepartment;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _customUniversityController.dispose();
    _customDepartmentController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final finalUniversity = _selectedUniversity == 'Diğer'
        ? _customUniversityController.text.trim()
        : (_selectedUniversity ?? '');

    final finalDepartment = _selectedDepartment == 'Diğer'
        ? (_customDepartmentController.text.trim().isEmpty
              ? 'Belirtilmedi'
              : _customDepartmentController.text.trim())
        : (_selectedDepartment ?? 'Belirtilmedi');

    if (_nameController.text.trim().isEmpty || finalUniversity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen ad soyad girin ve üniversitenizi belirtin.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final error = await _authService.registerStudent(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      university: finalUniversity,
      department: finalDepartment,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Öğrenci Kaydı')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Öğrenci E-postası (ornek@trakya.edu.tr)',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedUniversity,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Üniversite Seçin',
                    prefixIcon: Icon(Icons.account_balance_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.universities.map((uni) {
                    return DropdownMenuItem(value: uni, child: Text(uni));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedUniversity = val),
                ),
                if (_selectedUniversity == 'Diğer') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _customUniversityController,
                    decoration: const InputDecoration(
                      labelText: 'Üniversitenizin Adını Yazın',
                      prefixIcon: Icon(Icons.edit_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDepartment,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Bölüm Seçin (Opsiyonel)',
                    prefixIcon: Icon(Icons.book_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.departments.map((dept) {
                    return DropdownMenuItem(value: dept, child: Text(dept));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedDepartment = val),
                ),
                if (_selectedDepartment == 'Diğer') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _customDepartmentController,
                    decoration: const InputDecoration(
                      labelText: 'Bölümünüzün Adını Yazın',
                      prefixIcon: Icon(Icons.edit_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre (En az 6 karakter)',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kayıt Ol', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
