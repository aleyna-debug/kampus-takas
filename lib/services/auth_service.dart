import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Anlık oturum durumunu dinler
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // Sadece .edu.tr uzantılı öğrenci e-postası ile kayıt
  Future<String?> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!cleanEmail.endsWith('.edu.tr')) {
      return 'Kayıt olmak için geçerli bir .edu.tr öğrenci e-postası girmelisiniz.';
    }

    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      if (credential.user != null) {
        final newUser = UserModel(
          uid: credential.user!.uid,
          fullName: fullName.trim(),
          email: cleanEmail,
          university: university.trim(),
          department: department.trim(),
        );

        await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .set(newUser.toMap());
      }
      return null; // Hata yok, kayıt başarılı
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'Şifre en az 6 karakter olmalıdır.';
      } else if (e.code == 'email-already-in-use') {
        return 'Bu öğrenci e-postası ile zaten bir hesap mevcut.';
      } else if (e.code == 'invalid-email') {
        return 'Geçersiz e-posta formatı.';
      }
      return e.message ?? 'Kayıt sırasında bir hata oluştu.';
    } catch (e) {
      return 'Beklenmeyen bir hata oluştu: $e';
    }
  }

  // Giriş yapma
  Future<String?> loginStudent({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return null; // Giriş başarılı
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return 'E-posta veya şifre hatalı.';
      }
      return e.message ?? 'Giriş yapılamadı.';
    } catch (e) {
      return 'Beklenmeyen bir hata oluştu: $e';
    }
  }

  // Çıkış yapma
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
